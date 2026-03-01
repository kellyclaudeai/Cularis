//
//  RestaurantStoreTests.swift
//  CularisTests
//
//  Unit tests for RestaurantStore service CRUD operations and sync metadata
//

import XCTest
import SwiftData
@testable import Cularis

@MainActor
final class RestaurantStoreTests: XCTestCase {
    
    // MARK: - Properties
    
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var restaurantStore: RestaurantStore!
    
    // Test data
    let testUserId = UUID()
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        
        // Create in-memory ModelContainer for testing
        let schema = Schema([Restaurant.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        modelContext = modelContainer.mainContext
        
        // Initialize RestaurantStore with test context
        restaurantStore = RestaurantStore(modelContext: modelContext)
    }
    
    override func tearDown() async throws {
        // Clean up
        restaurantStore = nil
        modelContext = nil
        modelContainer = nil
        
        try await super.tearDown()
    }
    
    // MARK: - CRUD Tests
    
    func testCreate_successfullyPersistsRestaurant() async throws {
        // Given
        let restaurant = makeTestRestaurant(name: "Test Bistro")
        
        // When
        try restaurantStore.create(restaurant)
        
        // Then
        let fetched = try restaurantStore.read(id: restaurant.id)
        XCTAssertEqual(fetched.id, restaurant.id)
        XCTAssertEqual(fetched.name, "Test Bistro")
        XCTAssertTrue(fetched.needsSync, "New restaurant should be marked for sync")
    }
    
    func testCreate_setsNeedsSyncFlag() async throws {
        // Given
        let restaurant = makeTestRestaurant(name: "Sync Test")
        restaurant.needsSync = false // Explicitly set to false before creation
        
        // When
        try restaurantStore.create(restaurant)
        
        // Then
        XCTAssertTrue(restaurant.needsSync, "Create operation should set needsSync to true")
    }
    
    func testRead_returnsExistingRestaurant() async throws {
        // Given
        let restaurant = makeTestRestaurant(name: "Read Test")
        try restaurantStore.create(restaurant)
        
        // When
        let fetched = try restaurantStore.read(id: restaurant.id)
        
        // Then
        XCTAssertEqual(fetched.id, restaurant.id)
        XCTAssertEqual(fetched.name, "Read Test")
    }
    
    func testRead_throwsNotFoundError() async throws {
        // Given
        let nonExistentId = UUID()
        
        // When/Then
        XCTAssertThrowsError(try restaurantStore.read(id: nonExistentId)) { error in
            guard case RestaurantStoreError.notFound(let id) = error else {
                XCTFail("Expected notFound error, got \(error)")
                return
            }
            XCTAssertEqual(id, nonExistentId)
        }
    }
    
    func testUpdate_persistsChanges() async throws {
        // Given
        let restaurant = makeTestRestaurant(name: "Original Name")
        try restaurantStore.create(restaurant)
        
        // Reset sync flag to test update behavior
        restaurant.needsSync = false
        try modelContext.save()
        
        // When
        restaurant.name = "Updated Name"
        restaurant.coverageStatus = .visited
        try restaurantStore.update(restaurant)
        
        // Then
        let fetched = try restaurantStore.read(id: restaurant.id)
        XCTAssertEqual(fetched.name, "Updated Name")
        XCTAssertEqual(fetched.coverageStatus, .visited)
        XCTAssertTrue(fetched.needsSync, "Update operation should set needsSync to true")
    }
    
    func testUpdate_setsNeedsSyncFlag() async throws {
        // Given
        let restaurant = makeTestRestaurant(name: "Update Sync Test")
        try restaurantStore.create(restaurant)
        restaurant.needsSync = false
        try modelContext.save()
        
        // When
        restaurant.editorialNotes = "Added some notes"
        try restaurantStore.update(restaurant)
        
        // Then
        XCTAssertTrue(restaurant.needsSync, "Update operation should set needsSync to true")
    }
    
    func testDelete_removesRestaurant() async throws {
        // Given
        let restaurant = makeTestRestaurant(name: "Delete Test")
        try restaurantStore.create(restaurant)
        let restaurantId = restaurant.id
        
        // Verify it exists
        _ = try restaurantStore.read(id: restaurantId)
        
        // When
        try restaurantStore.delete(restaurant)
        
        // Then
        XCTAssertThrowsError(try restaurantStore.read(id: restaurantId)) { error in
            guard case RestaurantStoreError.notFound = error else {
                XCTFail("Expected notFound error after deletion")
                return
            }
        }
    }
    
    // MARK: - Query Method Tests
    
    func testFetchAll_returnsAllRestaurants() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "Restaurant A"))
        try restaurantStore.create(makeTestRestaurant(name: "Restaurant B"))
        try restaurantStore.create(makeTestRestaurant(name: "Restaurant C"))
        
        // When
        let restaurants = try restaurantStore.fetchAll()
        
        // Then
        XCTAssertEqual(restaurants.count, 3)
        let names = Set(restaurants.map { $0.name })
        XCTAssertTrue(names.contains("Restaurant A"))
        XCTAssertTrue(names.contains("Restaurant B"))
        XCTAssertTrue(names.contains("Restaurant C"))
    }
    
    func testFetchAll_returnsSortedByDateSaved() async throws {
        // Given
        let old = makeTestRestaurant(name: "Old", dateSaved: Date(timeIntervalSinceNow: -86400))
        let recent = makeTestRestaurant(name: "Recent", dateSaved: Date())
        let middle = makeTestRestaurant(name: "Middle", dateSaved: Date(timeIntervalSinceNow: -43200))
        
        try restaurantStore.create(old)
        try restaurantStore.create(recent)
        try restaurantStore.create(middle)
        
        // When
        let restaurants = try restaurantStore.fetchAll()
        
        // Then (default sort is descending by dateSaved)
        XCTAssertEqual(restaurants[0].name, "Recent")
        XCTAssertEqual(restaurants[1].name, "Middle")
        XCTAssertEqual(restaurants[2].name, "Old")
    }
    
    func testFetchByStatus_filtersCorrectly() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "Want", status: .wantToVisit))
        try restaurantStore.create(makeTestRestaurant(name: "Visited 1", status: .visited))
        try restaurantStore.create(makeTestRestaurant(name: "Visited 2", status: .visited))
        try restaurantStore.create(makeTestRestaurant(name: "Published", status: .published))
        
        // When
        let visitedRestaurants = try restaurantStore.fetchByStatus(.visited)
        
        // Then
        XCTAssertEqual(visitedRestaurants.count, 2)
        XCTAssertTrue(visitedRestaurants.allSatisfy { $0.coverageStatus == .visited })
    }
    
    func testFetchByCuisine_filtersCorrectly() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "Italian 1", cuisines: ["Italian", "Pizza"]))
        try restaurantStore.create(makeTestRestaurant(name: "Italian 2", cuisines: ["Italian"]))
        try restaurantStore.create(makeTestRestaurant(name: "French", cuisines: ["French", "Fine Dining"]))
        
        // When
        let italianRestaurants = try restaurantStore.fetchByCuisine("Italian")
        
        // Then
        XCTAssertEqual(italianRestaurants.count, 2)
        XCTAssertTrue(italianRestaurants.allSatisfy { $0.cuisineTypes.contains("Italian") })
    }
    
    func testFetchByTag_filtersCorrectly() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "Tagged 1", tags: ["michelin", "expensive"]))
        try restaurantStore.create(makeTestRestaurant(name: "Tagged 2", tags: ["michelin"]))
        try restaurantStore.create(makeTestRestaurant(name: "Untagged", tags: ["casual"]))
        
        // When
        let michelinRestaurants = try restaurantStore.fetchByTag("michelin")
        
        // Then
        XCTAssertEqual(michelinRestaurants.count, 2)
        XCTAssertTrue(michelinRestaurants.allSatisfy { $0.tags.contains("michelin") })
    }
    
    // MARK: - Search Tests
    
    func testSearch_findsByName() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "The French Laundry"))
        try restaurantStore.create(makeTestRestaurant(name: "French Bistro"))
        try restaurantStore.create(makeTestRestaurant(name: "Italian Place"))
        
        // When
        let results = try restaurantStore.search("French")
        
        // Then
        XCTAssertEqual(results.count, 2)
        XCTAssertTrue(results.allSatisfy { $0.name.contains("French") })
    }
    
    func testSearch_findsByEditorialNotes() async throws {
        // Given
        var restaurant = makeTestRestaurant(name: "Test Restaurant")
        restaurant.editorialNotes = "Amazing truffle pasta"
        try restaurantStore.create(restaurant)
        
        // When
        let results = try restaurantStore.search("truffle")
        
        // Then
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.id, restaurant.id)
    }
    
    func testSearch_findsByTags() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "Tagged", tags: ["vegan-friendly", "outdoor-seating"]))
        try restaurantStore.create(makeTestRestaurant(name: "Other", tags: ["kid-friendly"]))
        
        // When
        let results = try restaurantStore.search("vegan")
        
        // Then
        XCTAssertEqual(results.count, 1)
        XCTAssertTrue(results.first?.tags.contains { $0.contains("vegan") } ?? false)
    }
    
    func testSearch_isCaseInsensitive() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "French Bistro"))
        
        // When
        let lowerResults = try restaurantStore.search("french")
        let upperResults = try restaurantStore.search("FRENCH")
        let mixedResults = try restaurantStore.search("FrEnCh")
        
        // Then
        XCTAssertEqual(lowerResults.count, 1)
        XCTAssertEqual(upperResults.count, 1)
        XCTAssertEqual(mixedResults.count, 1)
    }
    
    func testSearch_returnsEmptyForNoMatches() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "Italian Place"))
        
        // When
        let results = try restaurantStore.search("Sushi")
        
        // Then
        XCTAssertEqual(results.count, 0)
    }
    
    // MARK: - Sync Metadata Tests
    
    func testFetchNeedingSync_returnsOnlyUnsyncedRestaurants() async throws {
        // Given
        let synced = makeTestRestaurant(name: "Synced")
        synced.needsSync = false
        try restaurantStore.create(synced)
        
        let unsynced1 = makeTestRestaurant(name: "Unsynced 1")
        try restaurantStore.create(unsynced1)
        
        let unsynced2 = makeTestRestaurant(name: "Unsynced 2")
        try restaurantStore.create(unsynced2)
        
        // When
        let needingSync = try restaurantStore.fetchNeedingSync()
        
        // Then
        XCTAssertEqual(needingSync.count, 2)
        XCTAssertTrue(needingSync.allSatisfy { $0.needsSync })
    }
    
    func testMarkAsSynced_updatesSyncMetadata() async throws {
        // Given
        let restaurant = makeTestRestaurant(name: "To Sync")
        try restaurantStore.create(restaurant)
        XCTAssertTrue(restaurant.needsSync)
        XCTAssertNil(restaurant.lastSyncedAt)
        
        // When
        try restaurantStore.markAsSynced(restaurant)
        
        // Then
        XCTAssertFalse(restaurant.needsSync)
        XCTAssertNotNil(restaurant.lastSyncedAt)
        XCTAssertEqual(restaurant.lastSyncedAt?.timeIntervalSinceNow ?? -1000, 0, accuracy: 2.0)
    }
    
    func testMarkAsSyncedBatch_updatesSyncMetadataForAll() async throws {
        // Given
        let restaurant1 = makeTestRestaurant(name: "Batch 1")
        let restaurant2 = makeTestRestaurant(name: "Batch 2")
        try restaurantStore.create(restaurant1)
        try restaurantStore.create(restaurant2)
        
        // When
        try restaurantStore.markAsSynced([restaurant1, restaurant2])
        
        // Then
        XCTAssertFalse(restaurant1.needsSync)
        XCTAssertFalse(restaurant2.needsSync)
        XCTAssertNotNil(restaurant1.lastSyncedAt)
        XCTAssertNotNil(restaurant2.lastSyncedAt)
    }
    
    // MARK: - Utility Method Tests
    
    func testCount_returnsCorrectTotal() async throws {
        // Given
        try restaurantStore.create(makeTestRestaurant(name: "One"))
        try restaurantStore.create(makeTestRestaurant(name: "Two"))
        try restaurantStore.create(makeTestRestaurant(name: "Three"))
        
        // When
        let count = try restaurantStore.count()
        
        // Then
        XCTAssertEqual(count, 3)
    }
    
    func testCountNeedingSync_returnsCorrectTotal() async throws {
        // Given
        let synced = makeTestRestaurant(name: "Synced")
        synced.needsSync = false
        try restaurantStore.create(synced)
        
        try restaurantStore.create(makeTestRestaurant(name: "Unsynced 1"))
        try restaurantStore.create(makeTestRestaurant(name: "Unsynced 2"))
        
        // When
        let count = try restaurantStore.countNeedingSync()
        
        // Then
        XCTAssertEqual(count, 2)
    }
    
    // MARK: - Thread Safety Tests
    
    func testMainActorIsolation() async throws {
        // This test verifies that RestaurantStore is @MainActor isolated
        // If compilation succeeds, the isolation is working correctly
        
        // Given
        let restaurant = makeTestRestaurant(name: "Thread Safety Test")
        
        // When/Then - These should all execute on MainActor
        await MainActor.run {
            XCTAssertNoThrow(try restaurantStore.create(restaurant))
            XCTAssertNoThrow(try restaurantStore.read(id: restaurant.id))
            XCTAssertNoThrow(try restaurantStore.update(restaurant))
            XCTAssertNoThrow(try restaurantStore.delete(restaurant))
        }
    }
    
    // MARK: - Helper Methods
    
    private func makeTestRestaurant(
        name: String,
        cuisines: [String] = ["Test Cuisine"],
        city: String = "Test City",
        status: CoverageStatus = .wantToVisit,
        tags: [String] = [],
        dateSaved: Date = Date()
    ) -> Restaurant {
        Restaurant(
            userId: testUserId,
            name: name,
            cuisineTypes: cuisines,
            city: city,
            coverageStatus: status,
            tags: tags,
            dateSaved: dateSaved
        )
    }
}
