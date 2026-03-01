//
//  FilterStateTests.swift
//  CularisTests
//
//  Unit tests for FilterState active count logic
//  Story 3.3: Filter Button & Active Count Badge
//

import XCTest
@testable import Cularis

final class FilterStateTests: XCTestCase {
    
    var filterState: FilterState!
    
    override func setUp() {
        super.setUp()
        filterState = FilterState()
    }
    
    override func tearDown() {
        filterState = nil
        super.tearDown()
    }
    
    // MARK: - Active Count Tests
    
    func testActiveFilterCount_noFilters_returnsZero() {
        // Given: No filters active
        
        // Then: Count should be 0
        XCTAssertEqual(filterState.activeFilterCount, 0)
        XCTAssertFalse(filterState.hasActiveFilters)
    }
    
    func testActiveFilterCount_oneCoverageStatus_returnsOne() {
        // Given: One coverage status filter
        filterState.coverageStatuses.insert(.visited)
        
        // Then: Count should be 1
        XCTAssertEqual(filterState.activeFilterCount, 1)
        XCTAssertTrue(filterState.hasActiveFilters)
    }
    
    func testActiveFilterCount_multipleCoverageStatuses_countsAsOne() {
        // Given: Multiple coverage status filters
        filterState.coverageStatuses.insert(.visited)
        filterState.coverageStatuses.insert(.reviewed)
        
        // Then: Count should be 1 (all coverages count as one filter type)
        XCTAssertEqual(filterState.activeFilterCount, 1)
    }
    
    func testActiveFilterCount_oneCuisine_returnsOne() {
        // Given: One cuisine filter
        filterState.cuisineTypes.insert("Italian")
        
        // Then: Count should be 1
        XCTAssertEqual(filterState.activeFilterCount, 1)
        XCTAssertTrue(filterState.hasActiveFilters)
    }
    
    func testActiveFilterCount_oneCity_returnsOne() {
        // Given: One city filter
        filterState.cities.insert("San Francisco")
        
        // Then: Count should be 1
        XCTAssertEqual(filterState.activeFilterCount, 1)
    }
    
    func testActiveFilterCount_oneSourceType_returnsOne() {
        // Given: One source type filter
        filterState.sourceTypes.insert(.friend)
        
        // Then: Count should be 1
        XCTAssertEqual(filterState.activeFilterCount, 1)
    }
    
    func testActiveFilterCount_oneTag_returnsOne() {
        // Given: One tag filter
        filterState.tags.insert("brunch")
        
        // Then: Count should be 1
        XCTAssertEqual(filterState.activeFilterCount, 1)
    }
    
    func testActiveFilterCount_allFilterTypes_returnsFive() {
        // Given: One filter from each type
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        filterState.cities.insert("San Francisco")
        filterState.sourceTypes.insert(.friend)
        filterState.tags.insert("brunch")
        
        // Then: Count should be 5 (one per filter type)
        XCTAssertEqual(filterState.activeFilterCount, 5)
        XCTAssertTrue(filterState.hasActiveFilters)
    }
    
    func testActiveFilterCount_multiplePerType_returnsFive() {
        // Given: Multiple filters from each type
        filterState.coverageStatuses.insert(.visited)
        filterState.coverageStatuses.insert(.reviewed)
        
        filterState.cuisineTypes.insert("Italian")
        filterState.cuisineTypes.insert("French")
        
        filterState.cities.insert("San Francisco")
        filterState.cities.insert("Berkeley")
        
        filterState.sourceTypes.insert(.friend)
        filterState.sourceTypes.insert(.newsletter)
        
        filterState.tags.insert("brunch")
        filterState.tags.insert("date-night")
        
        // Then: Count should still be 5 (one per filter type, not per individual filter)
        XCTAssertEqual(filterState.activeFilterCount, 5)
    }
    
    // MARK: - Clear Filters Tests
    
    func testClearAll_removesAllFilters() {
        // Given: Multiple active filters
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        filterState.cities.insert("San Francisco")
        filterState.sourceTypes.insert(.friend)
        filterState.tags.insert("brunch")
        
        // When: Clearing all filters
        filterState.clearAll()
        
        // Then: All filters should be empty
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
        XCTAssertTrue(filterState.cuisineTypes.isEmpty)
        XCTAssertTrue(filterState.cities.isEmpty)
        XCTAssertTrue(filterState.sourceTypes.isEmpty)
        XCTAssertTrue(filterState.tags.isEmpty)
        XCTAssertEqual(filterState.activeFilterCount, 0)
        XCTAssertFalse(filterState.hasActiveFilters)
    }
    
    // MARK: - Restaurant Matching Tests
    
    func testMatches_noFilters_matchesAll() {
        // Given: No filters active
        let restaurant = createTestRestaurant()
        
        // Then: All restaurants should match
        XCTAssertTrue(filterState.matches(restaurant))
    }
    
    func testMatches_coverageStatus_matchesCorrectly() {
        // Given: Coverage status filter for "visited"
        filterState.coverageStatuses.insert(.visited)
        
        let visitedRestaurant = createTestRestaurant(coverageStatus: .visited)
        let reviewedRestaurant = createTestRestaurant(coverageStatus: .reviewed)
        
        // Then: Only visited restaurant matches
        XCTAssertTrue(filterState.matches(visitedRestaurant))
        XCTAssertFalse(filterState.matches(reviewedRestaurant))
    }
    
    func testMatches_multipleCoverageStatuses_matchesAny() {
        // Given: Multiple coverage status filters
        filterState.coverageStatuses.insert(.visited)
        filterState.coverageStatuses.insert(.reviewed)
        
        let visitedRestaurant = createTestRestaurant(coverageStatus: .visited)
        let reviewedRestaurant = createTestRestaurant(coverageStatus: .reviewed)
        let wantToVisitRestaurant = createTestRestaurant(coverageStatus: .wantToVisit)
        
        // Then: Visited or reviewed match, want-to-visit doesn't
        XCTAssertTrue(filterState.matches(visitedRestaurant))
        XCTAssertTrue(filterState.matches(reviewedRestaurant))
        XCTAssertFalse(filterState.matches(wantToVisitRestaurant))
    }
    
    func testMatches_cuisine_matchesCorrectly() {
        // Given: Cuisine filter for "Italian"
        filterState.cuisineTypes.insert("Italian")
        
        let italianRestaurant = createTestRestaurant(cuisineTypes: ["Italian", "French"])
        let japaneseRestaurant = createTestRestaurant(cuisineTypes: ["Japanese"])
        
        // Then: Restaurant with Italian matches
        XCTAssertTrue(filterState.matches(italianRestaurant))
        XCTAssertFalse(filterState.matches(japaneseRestaurant))
    }
    
    func testMatches_city_matchesCorrectly() {
        // Given: City filter for "San Francisco"
        filterState.cities.insert("San Francisco")
        
        let sfRestaurant = createTestRestaurant(city: "San Francisco")
        let berkeleyRestaurant = createTestRestaurant(city: "Berkeley")
        
        // Then: Only SF restaurant matches
        XCTAssertTrue(filterState.matches(sfRestaurant))
        XCTAssertFalse(filterState.matches(berkeleyRestaurant))
    }
    
    func testMatches_sourceType_matchesCorrectly() {
        // Given: Source type filter for "friend"
        filterState.sourceTypes.insert(.friend)
        
        let friendRestaurant = createTestRestaurant(sourceType: .friend)
        let newsletterRestaurant = createTestRestaurant(sourceType: .newsletter)
        let noSourceRestaurant = createTestRestaurant(sourceType: nil)
        
        // Then: Only friend source matches
        XCTAssertTrue(filterState.matches(friendRestaurant))
        XCTAssertFalse(filterState.matches(newsletterRestaurant))
        XCTAssertFalse(filterState.matches(noSourceRestaurant))
    }
    
    func testMatches_tags_matchesCorrectly() {
        // Given: Tag filter for "brunch"
        filterState.tags.insert("brunch")
        
        let brunchRestaurant = createTestRestaurant(tags: ["brunch", "date-night"])
        let dinnerRestaurant = createTestRestaurant(tags: ["dinner"])
        
        // Then: Restaurant with brunch tag matches
        XCTAssertTrue(filterState.matches(brunchRestaurant))
        XCTAssertFalse(filterState.matches(dinnerRestaurant))
    }
    
    func testMatches_multipleFilterTypes_requiresAll() {
        // Given: Multiple filter types (AND logic between types)
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        
        let matchesAll = createTestRestaurant(
            coverageStatus: .visited,
            cuisineTypes: ["Italian"]
        )
        let matchesCoverageOnly = createTestRestaurant(
            coverageStatus: .visited,
            cuisineTypes: ["Japanese"]
        )
        let matchesCuisineOnly = createTestRestaurant(
            coverageStatus: .reviewed,
            cuisineTypes: ["Italian"]
        )
        
        // Then: Only restaurant matching all filters matches
        XCTAssertTrue(filterState.matches(matchesAll))
        XCTAssertFalse(filterState.matches(matchesCoverageOnly))
        XCTAssertFalse(filterState.matches(matchesCuisineOnly))
    }
    
    // MARK: - Test Helpers
    
    private func createTestRestaurant(
        coverageStatus: CoverageStatus = .wantToVisit,
        cuisineTypes: [String] = ["Italian"],
        city: String = "San Francisco",
        sourceType: SourceType? = .friend,
        tags: [String] = ["brunch"]
    ) -> Restaurant {
        Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            cuisineTypes: cuisineTypes,
            city: city,
            coverageStatus: coverageStatus,
            sourceType: sourceType,
            tags: tags
        )
    }
}
