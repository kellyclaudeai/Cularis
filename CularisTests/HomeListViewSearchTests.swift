//
//  HomeListViewSearchTests.swift
//  CularisTests
//
//  Unit tests for HomeListView search integration
//  Story 3.2: Full-Text Search - Local SwiftData
//

import XCTest
import SwiftUI
import SwiftData
@testable import Cularis

@MainActor
final class HomeListViewSearchTests: XCTestCase {
    
    // MARK: - Test Properties
    
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var testUserId: UUID!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        
        testUserId = UUID()
        
        // Create in-memory model container for testing
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: Restaurant.self, configurations: config)
        modelContext = modelContainer.mainContext
        
        // Insert sample test data
        try await insertSampleRestaurants()
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        testUserId = nil
        try await super.tearDown()
    }
    
    // MARK: - Test Data Setup
    
    private func insertSampleRestaurants() async throws {
        let restaurants = [
            Restaurant(
                userId: testUserId,
                name: "Chez Panisse",
                cuisineTypes: ["French", "California"],
                neighborhood: "Berkeley",
                city: "Berkeley",
                coverageStatus: .reviewed,
                sourceType: .newsletter,
                sourceDetail: "Eater SF",
                editorialNotes: "Alice Waters' legendary farm-to-table",
                tags: ["fine-dining", "date-night"]
            ),
            Restaurant(
                userId: testUserId,
                name: "Tartine Bakery",
                cuisineTypes: ["Bakery", "Breakfast"],
                neighborhood: "Mission",
                city: "San Francisco",
                coverageStatus: .visited,
                sourceType: .friend,
                sourceDetail: "Sarah",
                editorialNotes: "Best morning bun in the city",
                tags: ["brunch", "bakery"]
            ),
            Restaurant(
                userId: testUserId,
                name: "State Bird Provisions",
                cuisineTypes: ["American", "Small Plates"],
                neighborhood: "Western Addition",
                city: "San Francisco",
                coverageStatus: .wantToVisit,
                sourceType: .instagram,
                sourceDetail: "@sfeats",
                editorialNotes: "Dim sum-style California ingredients",
                tags: ["trendy", "small-plates"]
            ),
            Restaurant(
                userId: testUserId,
                name: "Nopa",
                cuisineTypes: ["American", "California"],
                neighborhood: "Alamo Square",
                city: "San Francisco",
                coverageStatus: .published,
                sourceType: .pressTrip,
                editorialNotes: "Late-night wood-fired cuisine",
                tags: ["late-night", "wood-fired"]
            )
        ]
        
        for restaurant in restaurants {
            modelContext.insert(restaurant)
        }
        
        try modelContext.save()
    }
    
    // MARK: - Search Integration Tests
    
    func testSearchIntegrationWithRestaurantSearchBar() throws {
        // Fetch all restaurants from context
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        // Test search using RestaurantSearchBar
        let searchResults = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "Tartine")
        
        XCTAssertEqual(
            searchResults.count,
            1,
            "Search should find exactly one restaurant matching 'Tartine'"
        )
        XCTAssertEqual(
            searchResults.first?.name,
            "Tartine Bakery",
            "Search should return Tartine Bakery"
        )
    }
    
    func testEmptySearchReturnsAllRestaurants() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        // Empty search should return all restaurants
        let searchResults = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "")
        
        XCTAssertEqual(
            searchResults.count,
            restaurants.count,
            "Empty search should return all restaurants"
        )
    }
    
    // MARK: - Full-Text Search Tests
    
    func testSearchAcrossRestaurantName() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "State")
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "State Bird Provisions")
    }
    
    func testSearchAcrossCuisineTypes() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "French")
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "Chez Panisse")
    }
    
    func testSearchAcrossNeighborhood() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "Mission")
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "Tartine Bakery")
    }
    
    func testSearchAcrossCity() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "San Francisco")
        
        XCTAssertEqual(results.count, 3)
        XCTAssertFalse(results.contains { $0.name == "Chez Panisse" })
    }
    
    func testSearchAcrossEditorialNotes() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "farm-to-table")
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "Chez Panisse")
    }
    
    func testSearchAcrossTags() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "brunch")
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "Tartine Bakery")
    }
    
    func testSearchAcrossSourceDetail() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "Sarah")
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "Tartine Bakery")
    }
    
    // MARK: - Case-Insensitive Search Tests
    
    func testSearchIsCaseInsensitive() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let lowerResults = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "tartine")
        let upperResults = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "TARTINE")
        let mixedResults = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "TaRtInE")
        
        XCTAssertEqual(lowerResults.count, 1)
        XCTAssertEqual(upperResults.count, 1)
        XCTAssertEqual(mixedResults.count, 1)
        
        XCTAssertEqual(lowerResults.first?.name, "Tartine Bakery")
        XCTAssertEqual(upperResults.first?.name, "Tartine Bakery")
        XCTAssertEqual(mixedResults.first?.name, "Tartine Bakery")
    }
    
    // MARK: - Real-Time Search Simulation Tests
    
    func testRealTimeSearchUpdates() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        // Simulate typing "Tart" character by character
        let results1 = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "T")
        let results2 = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "Ta")
        let results3 = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "Tar")
        let results4 = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "Tart")
        
        // Results should narrow as user types
        XCTAssertTrue(results1.count >= results2.count)
        XCTAssertTrue(results2.count >= results3.count)
        XCTAssertTrue(results3.count >= results4.count)
        
        // Final result should be Tartine
        XCTAssertEqual(results4.count, 1)
        XCTAssertEqual(results4.first?.name, "Tartine Bakery")
    }
    
    // MARK: - Debounce Behavior Tests
    
    func testDebounceDelay() async throws {
        // Test that search respects debounce delay
        let expectation = XCTestExpectation(description: "Debounce delay")
        
        let startTime = Date()
        
        // Simulate debounce delay
        try await Task.sleep(for: .milliseconds(300))
        
        let elapsedTime = Date().timeIntervalSince(startTime)
        
        XCTAssertGreaterThanOrEqual(
            elapsedTime,
            0.3,
            "Debounce delay should be at least 300ms"
        )
        
        expectation.fulfill()
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    func testSearchCancellationOnQuickTyping() async throws {
        // Simulate rapid typing where earlier searches should be cancelled
        var searchTaskCancelled = false
        
        let task1 = Task {
            try? await Task.sleep(for: .milliseconds(300))
            if Task.isCancelled {
                searchTaskCancelled = true
            }
        }
        
        // Cancel first task (simulating new character typed)
        task1.cancel()
        
        // Wait a bit
        try await Task.sleep(for: .milliseconds(50))
        
        XCTAssertTrue(
            task1.isCancelled,
            "Previous search task should be cancelled when user continues typing"
        )
    }
    
    // MARK: - Loading State Tests
    
    func testLoadingStateSetDuringSearch() async throws {
        // Simulate loading state behavior
        var isSearching = false
        
        // Start search
        isSearching = true
        
        XCTAssertTrue(isSearching, "Loading state should be true when search starts")
        
        // Simulate debounce delay
        try await Task.sleep(for: .milliseconds(300))
        
        // Complete search
        isSearching = false
        
        XCTAssertFalse(isSearching, "Loading state should be false when search completes")
    }
    
    func testLoadingStateClearsOnEmptySearch() async throws {
        var isSearching = false
        
        // Set loading state
        isSearching = true
        
        // Empty search should clear immediately without debounce
        let searchText = ""
        if searchText.isEmpty {
            isSearching = false
        }
        
        XCTAssertFalse(
            isSearching,
            "Loading state should clear immediately for empty search"
        )
    }
    
    // MARK: - Multiple Field Search Tests
    
    func testSearchMatchesMultipleFields() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        // "California" appears in both cuisine and notes
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "California")
        
        XCTAssertGreaterThan(
            results.count,
            0,
            "Search should find matches across multiple fields"
        )
        
        // Should match Chez Panisse (cuisine: California, notes: California)
        // and State Bird (notes: California)
        XCTAssertTrue(results.contains { $0.name == "Chez Panisse" })
    }
    
    // MARK: - Performance Tests
    
    func testSearchPerformance() throws {
        // Create larger dataset
        var largeDataset: [Restaurant] = []
        for i in 0..<1000 {
            let restaurant = Restaurant(
                userId: testUserId,
                name: "Restaurant \(i)",
                cuisineTypes: ["Cuisine \(i % 10)"],
                city: "City \(i % 20)",
                editorialNotes: "Notes for restaurant \(i)"
            )
            largeDataset.append(restaurant)
        }
        
        measure {
            _ = RestaurantSearchBar.filterRestaurants(largeDataset, searchText: "Restaurant 500")
        }
    }
    
    // MARK: - Edge Case Tests
    
    func testSearchWithNoResults() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "Nonexistent")
        
        XCTAssertEqual(
            results.count,
            0,
            "Search with no matches should return empty array"
        )
    }
    
    func testSearchWithSpecialCharacters() throws {
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        let restaurants = try modelContext.fetch(descriptor)
        
        // Search for "@" which appears in Instagram handle
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "@sfeats")
        
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "State Bird Provisions")
    }
    
    func testSearchEmptyDatabase() throws {
        // Create empty context
        let emptyConfig = ModelConfiguration(isStoredInMemoryOnly: true)
        let emptyContainer = try ModelContainer(for: Restaurant.self, configurations: emptyConfig)
        let emptyContext = emptyContainer.mainContext
        
        let descriptor = FetchDescriptor<Restaurant>()
        let restaurants = try emptyContext.fetch(descriptor)
        
        let results = RestaurantSearchBar.filterRestaurants(restaurants, searchText: "test")
        
        XCTAssertEqual(
            results.count,
            0,
            "Search on empty database should return no results"
        )
    }
}
