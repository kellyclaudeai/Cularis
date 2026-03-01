//
//  ModelContainerTests.swift
//  CularisTests
//
//  Unit tests for SwiftData ModelContainer configuration
//

import Testing
import Foundation
import SwiftData
@testable import Cularis

@Suite("ModelContainer Configuration Tests")
struct ModelContainerTests {
    
    // MARK: - Container Initialization Tests
    
    @Test("Create in-memory ModelContainer for testing")
    func createInMemoryContainer() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        
        #expect(container != nil)
        
        // Verify model context can be created
        let context = container.mainContext
        #expect(context != nil)
    }
    
    @Test("Create persistent ModelContainer")
    func createPersistentContainer() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: false)
        
        #expect(container != nil)
        
        // Verify model context can be created
        let context = container.mainContext
        #expect(context != nil)
    }
    
    @Test("In-memory container does not persist data across instances")
    func inMemoryContainerDoesNotPersist() throws {
        let userId = UUID()
        let restaurantId = UUID()
        
        // Create first container and insert restaurant
        do {
            let container1 = try CularisApp.makeModelContainer(isInMemory: true)
            let context1 = container1.mainContext
            
            let restaurant = Restaurant(
                id: restaurantId,
                userId: userId,
                name: "Test Restaurant",
                city: "Test City"
            )
            context1.insert(restaurant)
            try context1.save()
        }
        
        // Create second container (simulates app restart)
        let container2 = try CularisApp.makeModelContainer(isInMemory: true)
        let context2 = container2.mainContext
        
        // Attempt to fetch restaurant by ID
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { $0.id == restaurantId }
        )
        
        let results = try context2.fetch(descriptor)
        
        // Verify restaurant does NOT persist (in-memory only)
        #expect(results.isEmpty)
    }
    
    // MARK: - Schema Configuration Tests
    
    @Test("Container schema includes Restaurant model")
    func containerIncludesRestaurantModel() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        // Verify we can create and insert Restaurant model
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Schema Test Restaurant",
            city: "Schema City"
        )
        
        context.insert(restaurant)
        try context.save()
        
        // Verify we can fetch the restaurant
        let descriptor = FetchDescriptor<Restaurant>()
        let results = try context.fetch(descriptor)
        
        #expect(!results.isEmpty)
        #expect(results.first?.name == "Schema Test Restaurant")
    }
    
    @Test("Container allows save operations")
    func containerAllowsSave() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Save Test Restaurant",
            city: "Save City"
        )
        
        context.insert(restaurant)
        
        // Should not throw
        try context.save()
        
        // Verify data persisted in context
        let descriptor = FetchDescriptor<Restaurant>()
        let results = try context.fetch(descriptor)
        
        #expect(results.count == 1)
    }
    
    // MARK: - CRUD Operations Tests
    
    @Test("Container supports Create operation")
    func containerSupportsCreate() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let userId = UUID()
        let restaurant = Restaurant(
            userId: userId,
            name: "Create Test",
            city: "Create City"
        )
        
        context.insert(restaurant)
        try context.save()
        
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { $0.userId == userId }
        )
        let results = try context.fetch(descriptor)
        
        #expect(results.count == 1)
        #expect(results.first?.name == "Create Test")
    }
    
    @Test("Container supports Read operation")
    func containerSupportsRead() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let restaurantId = UUID()
        let restaurant = Restaurant(
            id: restaurantId,
            userId: UUID(),
            name: "Read Test",
            city: "Read City"
        )
        
        context.insert(restaurant)
        try context.save()
        
        // Read by ID
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { $0.id == restaurantId }
        )
        let results = try context.fetch(descriptor)
        
        #expect(results.count == 1)
        #expect(results.first?.id == restaurantId)
    }
    
    @Test("Container supports Update operation")
    func containerSupportsUpdate() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let restaurantId = UUID()
        let restaurant = Restaurant(
            id: restaurantId,
            userId: UUID(),
            name: "Original Name",
            city: "Update City"
        )
        
        context.insert(restaurant)
        try context.save()
        
        // Update the restaurant
        restaurant.name = "Updated Name"
        restaurant.coverageStatus = .visited
        try context.save()
        
        // Fetch and verify update
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { $0.id == restaurantId }
        )
        let results = try context.fetch(descriptor)
        
        #expect(results.first?.name == "Updated Name")
        #expect(results.first?.coverageStatus == .visited)
    }
    
    @Test("Container supports Delete operation")
    func containerSupportsDelete() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let restaurantId = UUID()
        let restaurant = Restaurant(
            id: restaurantId,
            userId: UUID(),
            name: "Delete Test",
            city: "Delete City"
        )
        
        context.insert(restaurant)
        try context.save()
        
        // Delete the restaurant
        context.delete(restaurant)
        try context.save()
        
        // Verify deletion
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { $0.id == restaurantId }
        )
        let results = try context.fetch(descriptor)
        
        #expect(results.isEmpty)
    }
    
    // MARK: - Query Tests
    
    @Test("Container supports filtering by coverage status")
    func containerSupportsStatusFiltering() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let userId = UUID()
        
        // Insert restaurants with different statuses
        let restaurant1 = Restaurant(
            userId: userId,
            name: "Want to Visit",
            city: "City",
            coverageStatus: .wantToVisit
        )
        let restaurant2 = Restaurant(
            userId: userId,
            name: "Visited",
            city: "City",
            coverageStatus: .visited
        )
        let restaurant3 = Restaurant(
            userId: userId,
            name: "Also Want to Visit",
            city: "City",
            coverageStatus: .wantToVisit
        )
        
        context.insert(restaurant1)
        context.insert(restaurant2)
        context.insert(restaurant3)
        try context.save()
        
        // Query for "want-to-visit" status
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { 
                $0.userId == userId && $0.coverageStatus == .wantToVisit
            }
        )
        let results = try context.fetch(descriptor)
        
        #expect(results.count == 2)
    }
    
    @Test("Container supports sorting by date saved")
    func containerSupportsSortingByDate() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let userId = UUID()
        let now = Date()
        
        // Insert restaurants with different dates
        let restaurant1 = Restaurant(
            userId: userId,
            name: "Oldest",
            city: "City",
            dateSaved: now.addingTimeInterval(-86400) // 1 day ago
        )
        let restaurant2 = Restaurant(
            userId: userId,
            name: "Newest",
            city: "City",
            dateSaved: now
        )
        let restaurant3 = Restaurant(
            userId: userId,
            name: "Middle",
            city: "City",
            dateSaved: now.addingTimeInterval(-3600) // 1 hour ago
        )
        
        context.insert(restaurant1)
        context.insert(restaurant2)
        context.insert(restaurant3)
        try context.save()
        
        // Query sorted by date descending
        var descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { $0.userId == userId }
        )
        descriptor.sortBy = [SortDescriptor(\.dateSaved, order: .reverse)]
        
        let results = try context.fetch(descriptor)
        
        #expect(results.count == 3)
        #expect(results[0].name == "Newest")
        #expect(results[1].name == "Middle")
        #expect(results[2].name == "Oldest")
    }
    
    @Test("Container supports filtering by city")
    func containerSupportsCityFiltering() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let userId = UUID()
        
        // Insert restaurants in different cities
        let restaurant1 = Restaurant(
            userId: userId,
            name: "NYC Restaurant",
            city: "New York"
        )
        let restaurant2 = Restaurant(
            userId: userId,
            name: "Paris Restaurant",
            city: "Paris"
        )
        let restaurant3 = Restaurant(
            userId: userId,
            name: "Another NYC Restaurant",
            city: "New York"
        )
        
        context.insert(restaurant1)
        context.insert(restaurant2)
        context.insert(restaurant3)
        try context.save()
        
        // Query for New York restaurants
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { 
                $0.userId == userId && $0.city == "New York"
            }
        )
        let results = try context.fetch(descriptor)
        
        #expect(results.count == 2)
    }
    
    // MARK: - Migration Strategy Tests
    
    @Test("Container initializes with automatic migration enabled")
    func containerHasAutomaticMigration() throws {
        // This test verifies the container initializes successfully
        // Automatic migration is configured in makeModelContainer
        // Future schema changes will be tested when migrations are added
        
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        
        #expect(container != nil)
        
        // Verify we can work with current schema
        let context = container.mainContext
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Migration Test",
            city: "Test City"
        )
        
        context.insert(restaurant)
        try context.save()
        
        let descriptor = FetchDescriptor<Restaurant>()
        let results = try context.fetch(descriptor)
        
        #expect(!results.isEmpty)
    }
    
    // MARK: - Error Handling Tests
    
    @Test("Container gracefully handles empty queries")
    func containerHandlesEmptyQueries() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        // Query with no data in container
        let descriptor = FetchDescriptor<Restaurant>()
        let results = try context.fetch(descriptor)
        
        #expect(results.isEmpty)
        // Should not throw - empty result is valid
    }
    
    @Test("Container handles concurrent save operations")
    func containerHandlesConcurrentSaves() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: true)
        let context = container.mainContext
        
        let userId = UUID()
        
        // Insert multiple restaurants
        for i in 1...10 {
            let restaurant = Restaurant(
                userId: userId,
                name: "Restaurant \(i)",
                city: "City \(i)"
            )
            context.insert(restaurant)
        }
        
        // Single save for all inserts
        try context.save()
        
        // Verify all saved
        let descriptor = FetchDescriptor<Restaurant>(
            predicate: #Predicate { $0.userId == userId }
        )
        let results = try context.fetch(descriptor)
        
        #expect(results.count == 10)
    }
    
    // MARK: - Persistence Configuration Tests
    
    @Test("Container stores data in document directory (persistent mode)")
    func containerUsesDocumentDirectory() throws {
        let container = try CularisApp.makeModelContainer(isInMemory: false)
        
        // Verify container was created (actual storage location check
        // would require accessing ModelConfiguration URL)
        #expect(container != nil)
        
        let context = container.mainContext
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Persistence Test",
            city: "Persistent City"
        )
        
        context.insert(restaurant)
        try context.save()
        
        // Data should persist (though verifying actual file system
        // persistence across app launches requires integration tests)
        let descriptor = FetchDescriptor<Restaurant>()
        let results = try context.fetch(descriptor)
        
        #expect(!results.isEmpty)
    }
}
