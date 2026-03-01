//
//  HomeListViewFilterTests.swift
//  CularisTests
//
//  Unit tests for filter application in HomeListView
//  Story 3.6: Apply Filters to Home List
//

import XCTest
import SwiftUI
import SwiftData
@testable import Cularis

@MainActor
final class HomeListViewFilterTests: XCTestCase {
    
    // MARK: - Test Properties
    
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var filterState: FilterState!
    var testUserId: UUID!
    var sampleRestaurants: [Restaurant]!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        
        testUserId = UUID()
        filterState = FilterState()
        
        // Create in-memory model container for testing
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: Restaurant.self, configurations: config)
        modelContext = modelContainer.mainContext
        
        // Insert comprehensive sample test data
        try await insertSampleRestaurants()
        
        // Fetch sample restaurants for testing
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        sampleRestaurants = try modelContext.fetch(descriptor)
    }
    
    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        filterState = nil
        testUserId = nil
        sampleRestaurants = nil
        try await super.tearDown()
    }
    
    // MARK: - Test Data Setup
    
    private func insertSampleRestaurants() async throws {
        let restaurants = [
            // French restaurants in San Francisco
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
                name: "Jardinière",
                cuisineTypes: ["French"],
                neighborhood: "Hayes Valley",
                city: "San Francisco",
                coverageStatus: .visited,
                sourceType: .friend,
                sourceDetail: "Emma",
                editorialNotes: "Elegant French dining",
                tags: ["fine-dining", "romantic"]
            ),
            
            // Italian restaurants
            Restaurant(
                userId: testUserId,
                name: "Flour + Water",
                cuisineTypes: ["Italian", "Pasta"],
                neighborhood: "Mission",
                city: "San Francisco",
                coverageStatus: .visited,
                sourceType: .instagram,
                sourceDetail: "@sfoodie",
                editorialNotes: "Best pasta in the city",
                tags: ["pasta", "wine-bar"]
            ),
            Restaurant(
                userId: testUserId,
                name: "Delfina",
                cuisineTypes: ["Italian"],
                neighborhood: "Mission",
                city: "San Francisco",
                coverageStatus: .wantToVisit,
                sourceType: .newsletter,
                sourceDetail: "SF Chronicle",
                tags: ["neighborhood-gem"]
            ),
            
            // Japanese restaurants
            Restaurant(
                userId: testUserId,
                name: "Ozumo",
                cuisineTypes: ["Japanese", "Sushi"],
                neighborhood: "Embarcadero",
                city: "San Francisco",
                coverageStatus: .published,
                sourceType: .pressTrip,
                editorialNotes: "Modern Japanese with Bay views",
                tags: ["sushi", "views"]
            ),
            Restaurant(
                userId: testUserId,
                name: "Ramen Yamadaya",
                cuisineTypes: ["Japanese", "Ramen"],
                neighborhood: "Japantown",
                city: "San Francisco",
                coverageStatus: .wantToVisit,
                sourceType: .friend,
                sourceDetail: "David",
                tags: ["ramen", "casual"]
            ),
            
            // Oakland restaurants
            Restaurant(
                userId: testUserId,
                name: "Commis",
                cuisineTypes: ["French", "Contemporary"],
                neighborhood: "Piedmont",
                city: "Oakland",
                coverageStatus: .reviewed,
                sourceType: .newsletter,
                sourceDetail: "Eater",
                editorialNotes: "Michelin-starred fine dining",
                tags: ["michelin", "tasting-menu"]
            ),
            Restaurant(
                userId: testUserId,
                name: "Homeroom",
                cuisineTypes: ["American", "Comfort"],
                neighborhood: "Temescal",
                city: "Oakland",
                coverageStatus: .visited,
                sourceType: .friend,
                sourceDetail: "Alex",
                editorialNotes: "Best mac and cheese",
                tags: ["comfort-food", "casual"]
            ),
            
            // Various coverage statuses
            Restaurant(
                userId: testUserId,
                name: "Pizzetta 211",
                cuisineTypes: ["Italian", "Pizza"],
                neighborhood: "Richmond",
                city: "San Francisco",
                coverageStatus: .monitored,
                sourceType: .instagram,
                sourceDetail: "@pizzalover",
                tags: ["pizza", "neighborhood"]
            ),
            Restaurant(
                userId: testUserId,
                name: "Saison",
                cuisineTypes: ["Contemporary", "Tasting Menu"],
                neighborhood: "SoMa",
                city: "San Francisco",
                coverageStatus: .reviewed,
                sourceType: .pressTrip,
                editorialNotes: "Three Michelin stars",
                tags: ["michelin", "tasting-menu", "splurge"]
            )
        ]
        
        for restaurant in restaurants {
            modelContext.insert(restaurant)
        }
        
        try modelContext.save()
    }
    
    // MARK: - Filter Application Tests
    
    func testNoFilters_returnsAllRestaurants() throws {
        // Given: No active filters
        
        // When: Applying filter to all restaurants
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: All restaurants should be included
        XCTAssertEqual(
            filtered.count,
            sampleRestaurants.count,
            "No filters should return all restaurants"
        )
    }
    
    func testCoverageStatusFilter_filtersCorrectly() throws {
        // Given: Coverage status filter for visited
        filterState.coverageStatuses.insert(.visited)
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only visited restaurants should be included
        XCTAssertTrue(filtered.allSatisfy { $0.coverageStatus == .visited })
        XCTAssertEqual(filtered.count, 3) // Jardinière, Flour + Water, Homeroom
    }
    
    func testMultipleCoverageStatuses_filtersCorrectly() throws {
        // Given: Multiple coverage status filters
        filterState.coverageStatuses.insert(.visited)
        filterState.coverageStatuses.insert(.reviewed)
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only visited OR reviewed restaurants should be included
        XCTAssertTrue(filtered.allSatisfy {
            $0.coverageStatus == .visited || $0.coverageStatus == .reviewed
        })
        XCTAssertEqual(filtered.count, 6)
    }
    
    func testCuisineFilter_filtersCorrectly() throws {
        // Given: Cuisine filter for Italian
        filterState.cuisineTypes.insert("Italian")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only restaurants with Italian cuisine should be included
        XCTAssertTrue(filtered.allSatisfy { $0.cuisineTypes.contains("Italian") })
        XCTAssertEqual(filtered.count, 3) // Flour + Water, Delfina, Pizzetta 211
    }
    
    func testMultipleCuisines_filtersCorrectly() throws {
        // Given: Multiple cuisine filters
        filterState.cuisineTypes.insert("Italian")
        filterState.cuisineTypes.insert("French")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Restaurants with Italian OR French cuisine should be included
        XCTAssertTrue(filtered.allSatisfy {
            $0.cuisineTypes.contains("Italian") || $0.cuisineTypes.contains("French")
        })
        XCTAssertEqual(filtered.count, 6)
    }
    
    func testCityFilter_filtersCorrectly() throws {
        // Given: City filter for San Francisco
        filterState.cities.insert("San Francisco")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only San Francisco restaurants should be included
        XCTAssertTrue(filtered.allSatisfy { $0.city == "San Francisco" })
        XCTAssertEqual(filtered.count, 7)
    }
    
    func testMultipleCities_filtersCorrectly() throws {
        // Given: Multiple city filters
        filterState.cities.insert("San Francisco")
        filterState.cities.insert("Oakland")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: SF OR Oakland restaurants should be included
        XCTAssertTrue(filtered.allSatisfy {
            $0.city == "San Francisco" || $0.city == "Oakland"
        })
        XCTAssertEqual(filtered.count, 9)
    }
    
    func testSourceTypeFilter_filtersCorrectly() throws {
        // Given: Source type filter for friend
        filterState.sourceTypes.insert(.friend)
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only friend-sourced restaurants should be included
        XCTAssertTrue(filtered.allSatisfy { $0.sourceType == .friend })
        XCTAssertEqual(filtered.count, 3) // Jardinière, Ramen Yamadaya, Homeroom
    }
    
    func testMultipleSourceTypes_filtersCorrectly() throws {
        // Given: Multiple source type filters
        filterState.sourceTypes.insert(.friend)
        filterState.sourceTypes.insert(.newsletter)
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Friend OR newsletter sources should be included
        XCTAssertTrue(filtered.allSatisfy {
            $0.sourceType == .friend || $0.sourceType == .newsletter
        })
        XCTAssertEqual(filtered.count, 6)
    }
    
    func testTagFilter_filtersCorrectly() throws {
        // Given: Tag filter for fine-dining
        filterState.tags.insert("fine-dining")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only restaurants with fine-dining tag should be included
        XCTAssertTrue(filtered.allSatisfy { $0.tags.contains("fine-dining") })
        XCTAssertEqual(filtered.count, 2) // Chez Panisse, Jardinière
    }
    
    func testMultipleTags_filtersCorrectly() throws {
        // Given: Multiple tag filters
        filterState.tags.insert("michelin")
        filterState.tags.insert("casual")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Restaurants with michelin OR casual tags should be included
        XCTAssertTrue(filtered.allSatisfy {
            $0.tags.contains("michelin") || $0.tags.contains("casual")
        })
        XCTAssertEqual(filtered.count, 4) // Commis, Homeroom, Ramen Yamadaya, Saison
    }
    
    // MARK: - Combined Filter Tests (AND logic between categories)
    
    func testCombinedFilters_coverageAndCuisine() throws {
        // Given: Coverage status = visited AND cuisine = Italian
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only visited Italian restaurants should be included
        XCTAssertTrue(filtered.allSatisfy {
            $0.coverageStatus == .visited && $0.cuisineTypes.contains("Italian")
        })
        XCTAssertEqual(filtered.count, 1) // Flour + Water
        XCTAssertEqual(filtered.first?.name, "Flour + Water")
    }
    
    func testCombinedFilters_cityAndSource() throws {
        // Given: City = San Francisco AND source = newsletter
        filterState.cities.insert("San Francisco")
        filterState.sourceTypes.insert(.newsletter)
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only SF newsletter restaurants should be included
        XCTAssertTrue(filtered.allSatisfy {
            $0.city == "San Francisco" && $0.sourceType == .newsletter
        })
        XCTAssertEqual(filtered.count, 1) // Delfina
    }
    
    func testCombinedFilters_allCategories() throws {
        // Given: All filter categories active
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        filterState.cities.insert("San Francisco")
        filterState.sourceTypes.insert(.instagram)
        filterState.tags.insert("pasta")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Only restaurants matching ALL criteria should be included
        XCTAssertEqual(filtered.count, 1) // Flour + Water
        XCTAssertEqual(filtered.first?.name, "Flour + Water")
        
        let restaurant = filtered.first!
        XCTAssertEqual(restaurant.coverageStatus, .visited)
        XCTAssertTrue(restaurant.cuisineTypes.contains("Italian"))
        XCTAssertEqual(restaurant.city, "San Francisco")
        XCTAssertEqual(restaurant.sourceType, .instagram)
        XCTAssertTrue(restaurant.tags.contains("pasta"))
    }
    
    // MARK: - Filter + Search Combination Tests
    
    func testFilterAndSearch_bothApplied() throws {
        // Given: Cuisine filter for Italian AND search for "Mission"
        filterState.cuisineTypes.insert("Italian")
        let searchText = "Mission"
        
        // When: Applying both filter and search
        var filtered = sampleRestaurants.filter { filterState.matches($0) }
        filtered = RestaurantSearchBar.filterRestaurants(filtered, searchText: searchText)
        
        // Then: Only Italian restaurants in Mission should be included
        XCTAssertEqual(filtered.count, 2) // Flour + Water, Delfina
        XCTAssertTrue(filtered.allSatisfy {
            $0.cuisineTypes.contains("Italian") &&
            ($0.neighborhood == "Mission" || $0.city.contains("San Francisco"))
        })
    }
    
    func testFilterAndSearch_searchFirst() throws {
        // Given: Search first, then apply filter
        let searchText = "French"
        
        // When: Search first
        var results = RestaurantSearchBar.filterRestaurants(sampleRestaurants, searchText: searchText)
        
        // Then apply filter for San Francisco
        filterState.cities.insert("San Francisco")
        results = results.filter { filterState.matches($0) }
        
        // Then: Only French restaurants in SF
        XCTAssertEqual(results.count, 1) // Jardinière
        XCTAssertEqual(results.first?.name, "Jardinière")
    }
    
    func testFilterAndSearch_filterFirst() throws {
        // Given: Filter first, then apply search
        filterState.coverageStatuses.insert(.visited)
        
        // When: Filter first
        var results = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then search for "pasta"
        results = RestaurantSearchBar.filterRestaurants(results, searchText: "pasta")
        
        // Then: Only visited restaurants with pasta
        XCTAssertEqual(results.count, 1) // Flour + Water
        XCTAssertEqual(results.first?.name, "Flour + Water")
    }
    
    func testFilterAndSearch_noResults() throws {
        // Given: Incompatible filter and search
        filterState.cuisineTypes.insert("Japanese")
        let searchText = "Italian"
        
        // When: Applying both
        var filtered = sampleRestaurants.filter { filterState.matches($0) }
        filtered = RestaurantSearchBar.filterRestaurants(filtered, searchText: searchText)
        
        // Then: No results
        XCTAssertEqual(filtered.count, 0)
    }
    
    // MARK: - Empty State Tests
    
    func testEmptyResults_withFilters() throws {
        // Given: Filters that match nothing
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("NonexistentCuisine")
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Empty results
        XCTAssertEqual(filtered.count, 0)
        XCTAssertTrue(filterState.hasActiveFilters)
    }
    
    func testEmptyResults_withSearchAndFilters() throws {
        // Given: Search and filter that match nothing
        filterState.cities.insert("New York")
        let searchText = "pizza"
        
        // When: Applying both
        var filtered = sampleRestaurants.filter { filterState.matches($0) }
        filtered = RestaurantSearchBar.filterRestaurants(filtered, searchText: searchText)
        
        // Then: Empty results
        XCTAssertEqual(filtered.count, 0)
    }
    
    // MARK: - Filter Badge Count Tests
    
    func testActiveFilterCount_updatesCorrectly() throws {
        // Given: No filters
        XCTAssertEqual(filterState.activeFilterCount, 0)
        
        // When: Adding coverage filter
        filterState.coverageStatuses.insert(.visited)
        
        // Then: Count should be 1
        XCTAssertEqual(filterState.activeFilterCount, 1)
        
        // When: Adding cuisine filter
        filterState.cuisineTypes.insert("Italian")
        
        // Then: Count should be 2
        XCTAssertEqual(filterState.activeFilterCount, 2)
        
        // When: Adding multiple cuisines (same category)
        filterState.cuisineTypes.insert("French")
        
        // Then: Count should still be 2 (cuisines counted as one category)
        XCTAssertEqual(filterState.activeFilterCount, 2)
        
        // When: Adding city, source, and tag
        filterState.cities.insert("San Francisco")
        filterState.sourceTypes.insert(.friend)
        filterState.tags.insert("casual")
        
        // Then: Count should be 5 (all categories)
        XCTAssertEqual(filterState.activeFilterCount, 5)
    }
    
    func testClearFilters_resetsCount() throws {
        // Given: Multiple active filters
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        filterState.cities.insert("San Francisco")
        
        XCTAssertEqual(filterState.activeFilterCount, 3)
        
        // When: Clearing all filters
        filterState.clearAll()
        
        // Then: Count should be 0
        XCTAssertEqual(filterState.activeFilterCount, 0)
        XCTAssertFalse(filterState.hasActiveFilters)
    }
    
    // MARK: - Performance Tests
    
    func testFilterPerformance_1000Restaurants() async throws {
        // Given: 1000 restaurants
        var largeDataset: [Restaurant] = []
        for i in 0..<1000 {
            let restaurant = Restaurant(
                userId: testUserId,
                name: "Restaurant \(i)",
                cuisineTypes: ["Cuisine \(i % 10)"],
                city: "City \(i % 20)",
                coverageStatus: CoverageStatus.allCases[i % CoverageStatus.allCases.count],
                sourceType: SourceType.allCases[i % SourceType.allCases.count],
                tags: ["tag\(i % 5)"]
            )
            largeDataset.append(restaurant)
        }
        
        // Given: Multiple active filters
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Cuisine 5")
        filterState.cities.insert("City 10")
        
        // Measure filtering performance
        let startTime = Date()
        
        // When: Filtering large dataset
        let filtered = largeDataset.filter { filterState.matches($0) }
        
        let elapsedTime = Date().timeIntervalSince(startTime)
        
        // Then: Filtering should complete in < 100ms
        XCTAssertLessThan(
            elapsedTime,
            0.1,
            "Filtering 1000+ restaurants should complete in < 100ms (actual: \(elapsedTime * 1000)ms)"
        )
        
        // Verify filtering worked
        XCTAssertGreaterThan(filtered.count, 0)
        XCTAssertTrue(filtered.allSatisfy {
            $0.coverageStatus == .visited &&
            $0.cuisineTypes.contains("Cuisine 5") &&
            $0.city == "City 10"
        })
    }
    
    func testFilterAndSearchPerformance_1000Restaurants() async throws {
        // Given: 1000 restaurants
        var largeDataset: [Restaurant] = []
        for i in 0..<1000 {
            let restaurant = Restaurant(
                userId: testUserId,
                name: "Restaurant \(i)",
                cuisineTypes: ["Italian", "Cuisine \(i % 10)"],
                neighborhood: "Neighborhood \(i % 15)",
                city: "San Francisco",
                coverageStatus: .visited,
                editorialNotes: "Notes about restaurant \(i)"
            )
            largeDataset.append(restaurant)
        }
        
        // Given: Filter and search
        filterState.cuisineTypes.insert("Italian")
        let searchText = "Restaurant 5"
        
        // Measure combined filtering + search performance
        let startTime = Date()
        
        // When: Applying filter and search
        var filtered = largeDataset.filter { filterState.matches($0) }
        filtered = RestaurantSearchBar.filterRestaurants(filtered, searchText: searchText)
        
        let elapsedTime = Date().timeIntervalSince(startTime)
        
        // Then: Combined operation should complete in < 100ms
        XCTAssertLessThan(
            elapsedTime,
            0.1,
            "Filter + search on 1000+ restaurants should complete in < 100ms (actual: \(elapsedTime * 1000)ms)"
        )
        
        // Verify results
        XCTAssertGreaterThan(filtered.count, 0)
    }
    
    func testFilterPerformance_measureBlock() throws {
        // Given: Large dataset
        var largeDataset: [Restaurant] = []
        for i in 0..<2000 {
            let restaurant = Restaurant(
                userId: testUserId,
                name: "Restaurant \(i)",
                cuisineTypes: ["Cuisine \(i % 10)"],
                city: "City \(i % 20)",
                coverageStatus: CoverageStatus.allCases[i % CoverageStatus.allCases.count],
                tags: ["tag\(i % 5)"]
            )
            largeDataset.append(restaurant)
        }
        
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Cuisine 3")
        
        // Measure using XCTest performance block
        measure {
            _ = largeDataset.filter { filterState.matches($0) }
        }
    }
    
    // MARK: - Edge Case Tests
    
    func testFilter_restaurantWithNilSourceType() throws {
        // Given: Restaurant with nil sourceType
        let restaurant = Restaurant(
            userId: testUserId,
            name: "No Source Restaurant",
            cuisineTypes: ["American"],
            city: "San Francisco",
            sourceType: nil
        )
        modelContext.insert(restaurant)
        try modelContext.save()
        
        // Refresh sample restaurants
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        sampleRestaurants = try modelContext.fetch(descriptor)
        
        // Given: Source type filter
        filterState.sourceTypes.insert(.friend)
        
        // When: Filtering
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Restaurant with nil source should NOT be included
        XCTAssertFalse(filtered.contains { $0.name == "No Source Restaurant" })
    }
    
    func testFilter_restaurantWithEmptyCuisineTypes() throws {
        // Given: Restaurant with empty cuisine types
        let restaurant = Restaurant(
            userId: testUserId,
            name: "No Cuisine Restaurant",
            cuisineTypes: [],
            city: "San Francisco"
        )
        modelContext.insert(restaurant)
        try modelContext.save()
        
        // Refresh sample restaurants
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        sampleRestaurants = try modelContext.fetch(descriptor)
        
        // Given: Cuisine filter
        filterState.cuisineTypes.insert("Italian")
        
        // When: Filtering
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Restaurant with empty cuisines should NOT be included
        XCTAssertFalse(filtered.contains { $0.name == "No Cuisine Restaurant" })
    }
    
    func testFilter_restaurantWithEmptyTags() throws {
        // Given: Restaurant with empty tags
        let restaurant = Restaurant(
            userId: testUserId,
            name: "No Tags Restaurant",
            cuisineTypes: ["American"],
            city: "San Francisco",
            tags: []
        )
        modelContext.insert(restaurant)
        try modelContext.save()
        
        // Refresh sample restaurants
        let descriptor = FetchDescriptor<Restaurant>(
            sortBy: [SortDescriptor(\.dateSaved, order: .reverse)]
        )
        sampleRestaurants = try modelContext.fetch(descriptor)
        
        // Given: Tag filter
        filterState.tags.insert("casual")
        
        // When: Filtering
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Restaurant with empty tags should NOT be included
        XCTAssertFalse(filtered.contains { $0.name == "No Tags Restaurant" })
    }
    
    // MARK: - Real-World Scenario Tests
    
    func testRealWorldScenario_findVisitedItalianInSF() throws {
        // Given: User wants to find visited Italian restaurants in SF
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        filterState.cities.insert("San Francisco")
        
        // When: Applying filters
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Should find Flour + Water
        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.name, "Flour + Water")
        
        let restaurant = filtered.first!
        XCTAssertEqual(restaurant.coverageStatus, .visited)
        XCTAssertTrue(restaurant.cuisineTypes.contains("Italian"))
        XCTAssertEqual(restaurant.city, "San Francisco")
    }
    
    func testRealWorldScenario_findFriendRecommendations() throws {
        // Given: User wants to see friend recommendations
        filterState.sourceTypes.insert(.friend)
        
        // When: Applying filter
        let filtered = sampleRestaurants.filter { filterState.matches($0) }
        
        // Then: Should find 3 friend recommendations
        XCTAssertEqual(filtered.count, 3)
        XCTAssertTrue(filtered.allSatisfy { $0.sourceType == .friend })
        
        let names = Set(filtered.map { $0.name })
        XCTAssertTrue(names.contains("Jardinière"))
        XCTAssertTrue(names.contains("Ramen Yamadaya"))
        XCTAssertTrue(names.contains("Homeroom"))
    }
    
    func testRealWorldScenario_findMichelinStars() throws {
        // Given: User searching for Michelin-starred restaurants
        let searchText = "Michelin"
        
        // When: Searching
        let filtered = RestaurantSearchBar.filterRestaurants(sampleRestaurants, searchText: searchText)
        
        // Then: Should find restaurants with Michelin in notes or tags
        XCTAssertEqual(filtered.count, 2) // Commis, Saison
        
        let names = Set(filtered.map { $0.name })
        XCTAssertTrue(names.contains("Commis"))
        XCTAssertTrue(names.contains("Saison"))
    }
    
    func testRealWorldScenario_filterThenRefine() throws {
        // Given: User starts with broad filter, then refines
        
        // Step 1: Filter by city
        filterState.cities.insert("San Francisco")
        var filtered = sampleRestaurants.filter { filterState.matches($0) }
        XCTAssertEqual(filtered.count, 7)
        
        // Step 2: Add cuisine filter
        filterState.cuisineTypes.insert("Italian")
        filtered = sampleRestaurants.filter { filterState.matches($0) }
        XCTAssertEqual(filtered.count, 3)
        
        // Step 3: Add coverage status
        filterState.coverageStatuses.insert(.visited)
        filtered = sampleRestaurants.filter { filterState.matches($0) }
        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.name, "Flour + Water")
    }
}
