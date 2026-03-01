//
//  SyncService.swift
//  Cularis
//
//  Service for syncing local SwiftData changes with Supabase backend
//  Implements manual sync, conflict resolution, and batch operations
//

import Foundation
import SwiftData
import Supabase
import Observation

/// Result of a sync operation with success/failure counts
struct SyncResult {
    var uploadedCount: Int = 0
    var downloadedCount: Int = 0
    var failedCount: Int = 0
    var conflicts: [(restaurant: Restaurant, resolution: ConflictResolution)] = []
    
    var isSuccess: Bool {
        failedCount == 0
    }
    
    var totalProcessed: Int {
        uploadedCount + downloadedCount
    }
}

/// Conflict resolution strategy applied during sync
enum ConflictResolution {
    case localNewer      // Kept local version (local updated_at > server updated_at)
    case serverNewer     // Applied server version (server updated_at > local updated_at)
    case unchanged       // Timestamps equal, no changes needed
}

/// Errors that can occur during sync operations
enum SyncError: LocalizedError {
    case notAuthenticated
    case networkFailure(underlying: Error)
    case partialFailure(uploadFailed: Int, downloadFailed: Int)
    case invalidModelContext
    case supabaseError(underlying: Error)
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "User not authenticated. Please sign in to sync data."
        case .networkFailure(let error):
            return "Network error during sync: \(error.localizedDescription)"
        case .partialFailure(let uploadFailed, let downloadFailed):
            return "Sync partially failed. Upload failures: \(uploadFailed), Download failures: \(downloadFailed)"
        case .invalidModelContext:
            return "Invalid SwiftData context"
        case .supabaseError(let error):
            return "Supabase error: \(error.localizedDescription)"
        }
    }
}

/// Service for syncing local SwiftData changes with Supabase backend
@MainActor
@Observable
final class SyncService {
    
    // MARK: - Singleton
    
    /// Shared singleton instance
    static let shared = SyncService()
    
    // MARK: - Properties
    
    private let supabaseService: SupabaseService
    private let modelContext: ModelContext?
    
    /// Current sync state
    private(set) var isSyncing = false
    
    /// Last sync timestamp
    private(set) var lastSyncedAt: Date?
    
    /// Last sync result
    private(set) var lastSyncResult: SyncResult?
    
    // MARK: - Initialization
    
    init(
        supabaseService: SupabaseService = .shared,
        modelContext: ModelContext? = nil
    ) {
        self.supabaseService = supabaseService
        self.modelContext = modelContext
    }
    
    // MARK: - Manual Sync
    
    /// Manually trigger a full sync operation
    /// - Returns: SyncResult with counts of uploaded/downloaded/failed records
    /// - Throws: SyncError if sync fails
    func syncNow() async throws -> SyncResult {
        // Prevent concurrent sync operations
        guard !isSyncing else {
            throw SyncError.invalidModelContext
        }
        
        // Verify authentication
        guard let session = supabaseService.session else {
            throw SyncError.notAuthenticated
        }
        
        // Verify model context
        guard let context = modelContext else {
            throw SyncError.invalidModelContext
        }
        
        isSyncing = true
        defer { isSyncing = false }
        
        var result = SyncResult()
        
        do {
            // Step 1: Upload local changes (needsSync = true)
            let uploadResult = try await uploadLocalChanges(
                userId: UUID(uuidString: session.user.id.uuidString)!,
                context: context
            )
            result.uploadedCount = uploadResult.successCount
            result.failedCount += uploadResult.failedCount
            
            // Step 2: Download remote changes from Supabase
            let downloadResult = try await downloadRemoteChanges(
                userId: UUID(uuidString: session.user.id.uuidString)!,
                context: context
            )
            result.downloadedCount = downloadResult.successCount
            result.failedCount += downloadResult.failedCount
            result.conflicts = downloadResult.conflicts
            
            // Update last sync timestamp
            lastSyncedAt = Date()
            lastSyncResult = result
            
            // Throw partial failure if any operations failed
            if result.failedCount > 0 {
                throw SyncError.partialFailure(
                    uploadFailed: uploadResult.failedCount,
                    downloadFailed: downloadResult.failedCount
                )
            }
            
            return result
            
        } catch let error as SyncError {
            throw error
        } catch {
            throw SyncError.networkFailure(underlying: error)
        }
    }
    
    // MARK: - Upload (Local → Supabase)
    
    private struct UploadResult {
        var successCount: Int = 0
        var failedCount: Int = 0
    }
    
    /// Upload all local changes to Supabase
    private func uploadLocalChanges(userId: UUID, context: ModelContext) async throws -> UploadResult {
        var result = UploadResult()
        
        // Fetch all restaurants with needsSync = true
        let predicate = #Predicate<Restaurant> { restaurant in
            restaurant.needsSync == true && restaurant.userId == userId
        }
        
        let descriptor = FetchDescriptor<Restaurant>(predicate: predicate)
        
        let pendingRestaurants: [Restaurant]
        do {
            pendingRestaurants = try context.fetch(descriptor)
        } catch {
            throw SyncError.supabaseError(underlying: error)
        }
        
        guard !pendingRestaurants.isEmpty else {
            return result // No changes to upload
        }
        
        // Batch upsert to Supabase
        for restaurant in pendingRestaurants {
            do {
                // Encode restaurant to JSON-compatible dictionary
                let encoder = JSONEncoder()
                encoder.dateEncodingStrategy = .iso8601
                let jsonData = try encoder.encode(restaurant)
                
                // Decode to dictionary for Supabase
                let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: [])
                guard var restaurantDict = jsonObject as? [String: Any] else {
                    result.failedCount += 1
                    continue
                }
                
                // Convert UUID to string for Supabase
                restaurantDict["id"] = restaurant.id.uuidString
                restaurantDict["user_id"] = restaurant.userId.uuidString
                
                // Upsert to Supabase (INSERT or UPDATE based on primary key)
                try await supabaseService.executeWithRetry {
                    try await self.supabaseService.client
                        .from("restaurants")
                        .upsert(restaurantDict)
                        .execute()
                }
                
                // Mark as synced on success
                restaurant.needsSync = false
                restaurant.lastSyncedAt = Date()
                result.successCount += 1
                
            } catch {
                result.failedCount += 1
                print("⚠️ Failed to upload restaurant \(restaurant.id): \(error.localizedDescription)")
            }
        }
        
        // Save context to persist needsSync flag updates
        do {
            try context.save()
        } catch {
            throw SyncError.supabaseError(underlying: error)
        }
        
        return result
    }
    
    // MARK: - Download (Supabase → Local)
    
    private struct DownloadResult {
        var successCount: Int = 0
        var failedCount: Int = 0
        var conflicts: [(restaurant: Restaurant, resolution: ConflictResolution)] = []
    }
    
    /// Download all remote changes from Supabase and merge with local data
    private func downloadRemoteChanges(userId: UUID, context: ModelContext) async throws -> DownloadResult {
        var result = DownloadResult()
        
        // Fetch all user's restaurants from Supabase
        let remoteRestaurants: [Restaurant]
        do {
            let response = try await supabaseService.executeWithRetry {
                try await self.supabaseService.client
                    .from("restaurants")
                    .select()
                    .eq("user_id", value: userId.uuidString)
                    .execute()
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            remoteRestaurants = try decoder.decode([Restaurant].self, from: response.data)
            
        } catch {
            throw SyncError.supabaseError(underlying: error)
        }
        
        // Process each remote restaurant
        for remoteRestaurant in remoteRestaurants {
            do {
                // Check if restaurant exists locally
                let predicate = #Predicate<Restaurant> { restaurant in
                    restaurant.id == remoteRestaurant.id
                }
                let descriptor = FetchDescriptor<Restaurant>(predicate: predicate)
                let localRestaurants = try context.fetch(descriptor)
                
                if let localRestaurant = localRestaurants.first {
                    // Restaurant exists locally — apply conflict resolution
                    let resolution = resolveConflict(
                        local: localRestaurant,
                        remote: remoteRestaurant,
                        context: context
                    )
                    
                    if resolution != .unchanged {
                        result.conflicts.append((restaurant: localRestaurant, resolution: resolution))
                    }
                    
                } else {
                    // New restaurant from server — insert locally
                    let newRestaurant = Restaurant(
                        id: remoteRestaurant.id,
                        userId: remoteRestaurant.userId,
                        name: remoteRestaurant.name,
                        cuisineTypes: remoteRestaurant.cuisineTypes,
                        neighborhood: remoteRestaurant.neighborhood,
                        city: remoteRestaurant.city,
                        coverageStatus: remoteRestaurant.coverageStatus,
                        sourceType: remoteRestaurant.sourceType,
                        sourceDetail: remoteRestaurant.sourceDetail,
                        editorialNotes: remoteRestaurant.editorialNotes,
                        tags: remoteRestaurant.tags,
                        dateSaved: remoteRestaurant.dateSaved,
                        createdAt: remoteRestaurant.createdAt,
                        updatedAt: remoteRestaurant.updatedAt
                    )
                    newRestaurant.needsSync = false
                    newRestaurant.lastSyncedAt = Date()
                    
                    context.insert(newRestaurant)
                }
                
                result.successCount += 1
                
            } catch {
                result.failedCount += 1
                print("⚠️ Failed to process remote restaurant \(remoteRestaurant.id): \(error.localizedDescription)")
            }
        }
        
        // Save context to persist changes
        do {
            try context.save()
        } catch {
            throw SyncError.supabaseError(underlying: error)
        }
        
        return result
    }
    
    // MARK: - Conflict Resolution
    
    /// Resolve conflict between local and remote versions using last-write-wins
    /// - Parameters:
    ///   - local: Local restaurant record
    ///   - remote: Remote restaurant record from Supabase
    ///   - context: ModelContext for persistence
    /// - Returns: ConflictResolution indicating which version was kept
    private func resolveConflict(
        local: Restaurant,
        remote: Restaurant,
        context: ModelContext
    ) -> ConflictResolution {
        // Compare updated_at timestamps (last-write-wins)
        if remote.updatedAt > local.updatedAt {
            // Server is newer — apply remote changes
            applyRemoteChanges(to: local, from: remote)
            local.needsSync = false
            local.lastSyncedAt = Date()
            return .serverNewer
            
        } else if local.updatedAt > remote.updatedAt {
            // Local is newer — keep local changes (will sync on next upload)
            return .localNewer
            
        } else {
            // Timestamps equal — no changes needed
            local.needsSync = false
            local.lastSyncedAt = Date()
            return .unchanged
        }
    }
    
    /// Apply remote changes to local restaurant record
    private func applyRemoteChanges(to local: Restaurant, from remote: Restaurant) {
        local.name = remote.name
        local.cuisineTypes = remote.cuisineTypes
        local.neighborhood = remote.neighborhood
        local.city = remote.city
        local.coverageStatus = remote.coverageStatus
        local.sourceType = remote.sourceType
        local.sourceDetail = remote.sourceDetail
        local.editorialNotes = remote.editorialNotes
        local.tags = remote.tags
        local.dateSaved = remote.dateSaved
        local.createdAt = remote.createdAt
        local.updatedAt = remote.updatedAt
    }
}
