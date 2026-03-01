//
//  RestaurantStore.swift
//  Cularis
//
//  Service for local CRUD operations on Restaurant records using SwiftData
//  Thread-safe with @MainActor isolation, sync metadata management
//

import SwiftData
import Foundation

/// Errors that can occur during RestaurantStore operations
enum RestaurantStoreError: LocalizedError {
    case saveFailed(underlying: Error)
    case deleteFailed(underlying: Error)
    case fetchFailed(underlying: Error)
    case notFound(id: UUID)
    case invalidContext
    
    var errorDescription: String? {
        switch self {
        case .saveFailed(let error):
            return "Failed to save restaurant: \(error.localizedDescription)"
        case .deleteFailed(let error):
            return "Failed to delete restaurant: \(error.localizedDescription)"
        case .fetchFailed(let error):
            return "Failed to fetch restaurants: \(error.localizedDescription)"
        case .notFound(let id):
            return "Restaurant not found with ID: \(id.uuidString)"
        case .invalidContext:
            return "Invalid ModelContext"
        }
    }
}

/// Service for managing Restaurant records with local SwiftData persistence
@MainActor
final class RestaurantStore {
    
    // MARK: - Properties
    
    private let modelContext: ModelContext
    
    // MARK: - Initialization
    
    /// Initialize RestaurantStore with a ModelContext
    /// - Parameter modelContext: SwiftData ModelContext for persistence operations
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // MARK: - CRUD Operations
    
    /// Create and persist a new restaurant record
    /// - Parameter restaurant: Restaurant instance to persist
    /// - Throws: RestaurantStoreError.saveFailed if persistence fails
    func create(_ restaurant: Restaurant) throws {
        // Set sync metadata for new record
        restaurant.needsSync = true
        restaurant.updatedAt = Date()
        
        // Insert into context
        modelContext.insert(restaurant)
        
        // Save to persistent store
        do {
            try modelContext.save()
        } catch {
            throw RestaurantStoreError.saveFailed(underlying: error)
        }
    }
    
    /// Fetch a single restaurant by ID
    /// - Parameter id: UUID of the restaurant to fetch
    /// - Returns: Restaurant instance if found
    /// - Throws: RestaurantStoreError.notFound if restaurant doesn't exist, .fetchFailed on other errors
    func read(id: UUID) throws -> Restaurant {
        let predicate = #Predicate<Restaurant> { restaurant in
            restaurant.id == id
        }
        
        let descriptor = FetchDescriptor<Restaurant>(predicate: predicate)
        
        do {
            let results = try modelContext.fetch(descriptor)
            guard let restaurant = results.first else {
                throw RestaurantStoreError.notFound(id: id)
            }
            return restaurant
        } catch let error as RestaurantStoreError {
            throw error
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
    
    /// Update an existing restaurant record
    /// - Parameter restaurant: Restaurant instance with updated properties
    /// - Throws: RestaurantStoreError.saveFailed if persistence fails
    func update(_ restaurant: Restaurant) throws {
        // Set sync metadata for updated record
        restaurant.needsSync = true
        restaurant.updatedAt = Date()
        
        // Save changes to persistent store
        do {
            try modelContext.save()
        } catch {
            throw RestaurantStoreError.saveFailed(underlying: error)
        }
    }
    
    /// Delete a restaurant record
    /// - Parameter restaurant: Restaurant instance to delete
    /// - Throws: RestaurantStoreError.deleteFailed if deletion fails
    func delete(_ restaurant: Restaurant) throws {
        // Mark for sync before deletion (tombstone pattern)
        restaurant.needsSync = true
        
        // Delete from context
        modelContext.delete(restaurant)
        
        // Save deletion to persistent store
        do {
            try modelContext.save()
        } catch {
            throw RestaurantStoreError.deleteFailed(underlying: error)
        }
    }
    
    // MARK: - Query Methods
    
    /// Fetch all restaurants, optionally sorted
    /// - Parameter sortBy: Sort descriptor (default: sorted by dateSaved descending)
    /// - Returns: Array of all Restaurant records
    /// - Throws: RestaurantStoreError.fetchFailed on query errors
    func fetchAll(sortBy: [SortDescriptor<Restaurant>] = [SortDescriptor(\.dateSaved, order: .reverse)]) throws -> [Restaurant] {
        let descriptor = FetchDescriptor<Restaurant>(sortBy: sortBy)
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
    
    /// Fetch restaurants by coverage status
    /// - Parameter status: CoverageStatus to filter by
    /// - Returns: Array of matching Restaurant records
    /// - Throws: RestaurantStoreError.fetchFailed on query errors
    func fetchByStatus(_ status: CoverageStatus) throws -> [Restaurant] {
        let predicate = #Predicate<Restaurant> { restaurant in
            restaurant.coverageStatus == status
        }
        
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
    
    /// Fetch restaurants by cuisine type
    /// - Parameter cuisine: Cuisine type string to match
    /// - Returns: Array of matching Restaurant records
    /// - Throws: RestaurantStoreError.fetchFailed on query errors
    func fetchByCuisine(_ cuisine: String) throws -> [Restaurant] {
        let predicate = #Predicate<Restaurant> { restaurant in
            restaurant.cuisineTypes.contains(cuisine)
        }
        
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
    
    /// Fetch restaurants by tag
    /// - Parameter tag: Tag string to match
    /// - Returns: Array of matching Restaurant records
    /// - Throws: RestaurantStoreError.fetchFailed on query errors
    func fetchByTag(_ tag: String) throws -> [Restaurant] {
        let predicate = #Predicate<Restaurant> { restaurant in
            restaurant.tags.contains(tag)
        }
        
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
    
    // MARK: - Search Methods
    
    /// Full-text search across restaurant name, editorial notes, and tags
    /// - Parameter searchText: Text to search for (case-insensitive)
    /// - Returns: Array of matching Restaurant records
    /// - Throws: RestaurantStoreError.fetchFailed on query errors
    func search(_ searchText: String) throws -> [Restaurant] {
        // Fetch all restaurants and filter in memory
        // Note: SwiftData predicates don't support lowercased() function
        // For production, this should use Supabase full-text search for large datasets
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        
        do {
            let allRestaurants = try modelContext.fetch(descriptor)
            let lowercasedSearch = searchText.lowercased()
            
            return allRestaurants.filter { restaurant in
                restaurant.name.lowercased().contains(lowercasedSearch) ||
                (restaurant.editorialNotes?.lowercased().contains(lowercasedSearch) ?? false) ||
                restaurant.tags.contains { tag in
                    tag.lowercased().contains(lowercasedSearch)
                }
            }
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
    
    // MARK: - Sync Metadata Management
    
    /// Fetch all restaurants that need to be synced to Supabase
    /// - Returns: Array of Restaurant records with needsSync = true
    /// - Throws: RestaurantStoreError.fetchFailed on query errors
    func fetchNeedingSync() throws -> [Restaurant] {
        let predicate = #Predicate<Restaurant> { restaurant in
            restaurant.needsSync == true
        }
        
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.updatedAt, order: .forward)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
    
    /// Mark a restaurant as successfully synced
    /// - Parameter restaurant: Restaurant instance to mark as synced
    /// - Throws: RestaurantStoreError.saveFailed if persistence fails
    func markAsSynced(_ restaurant: Restaurant) throws {
        restaurant.needsSync = false
        restaurant.lastSyncedAt = Date()
        
        do {
            try modelContext.save()
        } catch {
            throw RestaurantStoreError.saveFailed(underlying: error)
        }
    }
    
    /// Mark multiple restaurants as successfully synced (batch operation)
    /// - Parameter restaurants: Array of Restaurant instances to mark as synced
    /// - Throws: RestaurantStoreError.saveFailed if persistence fails
    func markAsSynced(_ restaurants: [Restaurant]) throws {
        let now = Date()
        for restaurant in restaurants {
            restaurant.needsSync = false
            restaurant.lastSyncedAt = now
        }
        
        do {
            try modelContext.save()
        } catch {
            throw RestaurantStoreError.saveFailed(underlying: error)
        }
    }
    
    // MARK: - Utility Methods
    
    /// Get count of all restaurants
    /// - Returns: Total number of Restaurant records
    /// - Throws: RestaurantStoreError.fetchFailed on query errors
    func count() throws -> Int {
        let descriptor = FetchDescriptor<Restaurant>()
        
        do {
            let results = try modelContext.fetch(descriptor)
            return results.count
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
    
    /// Get count of restaurants needing sync
    /// - Returns: Number of Restaurant records with needsSync = true
    /// - Throws: RestaurantStoreError.fetchFailed on query errors
    func countNeedingSync() throws -> Int {
        let predicate = #Predicate<Restaurant> { restaurant in
            restaurant.needsSync == true
        }
        
        let descriptor = FetchDescriptor<Restaurant>(predicate: predicate)
        
        do {
            let results = try modelContext.fetch(descriptor)
            return results.count
        } catch {
            throw RestaurantStoreError.fetchFailed(underlying: error)
        }
    }
}
