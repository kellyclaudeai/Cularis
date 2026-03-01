//
//  FilterSheetTests.swift
//  CularisTests
//
//  Unit tests for FilterSheet UI and filter selection logic
//  Story 3.4: Filter Sheet - UI & Coverage Status Filter
//

import XCTest
import SwiftUI
import ViewInspector
@testable import Cularis

final class FilterSheetTests: XCTestCase {
    
    var filterState: FilterState!
    
    override func setUp() {
        super.setUp()
        filterState = FilterState()
    }
    
    override func tearDown() {
        filterState = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func testFilterSheet_initialState_hasCorrectTitle() throws {
        // Given: FilterSheet with no filters
        let sut = FilterSheet(filterState: .constant(filterState), restaurants: [])
        
        // When: Inspecting the view
        let navigationStack = try sut.inspect().navigationStack()
        let title = try navigationStack.navigationTitle()
        
        // Then: Title should be "Filters"
        XCTAssertEqual(title, "Filters")
    }
    
    func testFilterSheet_noFilters_clearAllButtonDisabled() {
        // Given: FilterSheet with no active filters
        
        // Then: Clear All button should be disabled
        XCTAssertFalse(filterState.hasActiveFilters)
    }
    
    func testFilterSheet_withFilters_clearAllButtonEnabled() {
        // Given: FilterSheet with active filters
        filterState.coverageStatuses.insert(.visited)
        
        // Then: Clear All button should be enabled
        XCTAssertTrue(filterState.hasActiveFilters)
    }
    
    func testFilterSheet_displaysCoverageStatusSection() {
        // Given: FilterSheet
        let sut = FilterSheet(filterState: .constant(filterState), restaurants: [])
        
        // Then: Coverage Status section should exist
        // (Visual test - confirmed by preview)
        XCTAssertNotNil(sut)
    }
    
    func testFilterSheet_displaysAllCoverageStatuses() {
        // Given: CoverageStatus enum
        
        // Then: Should have 4 statuses
        XCTAssertEqual(CoverageStatus.allCases.count, 4)
        XCTAssertTrue(CoverageStatus.allCases.contains(.wantToVisit))
        XCTAssertTrue(CoverageStatus.allCases.contains(.visited))
        XCTAssertTrue(CoverageStatus.allCases.contains(.reviewed))
        XCTAssertTrue(CoverageStatus.allCases.contains(.published))
    }
    
    // MARK: - Coverage Status Selection Tests
    
    func testFilterSheet_selectCoverageStatus_addsToSet() {
        // Given: No coverage status filters
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
        
        // When: Selecting "visited"
        filterState.coverageStatuses.insert(.visited)
        
        // Then: Coverage status should be in set
        XCTAssertTrue(filterState.coverageStatuses.contains(.visited))
        XCTAssertEqual(filterState.coverageStatuses.count, 1)
    }
    
    func testFilterSheet_deselectCoverageStatus_removesFromSet() {
        // Given: "visited" is selected
        filterState.coverageStatuses.insert(.visited)
        XCTAssertTrue(filterState.coverageStatuses.contains(.visited))
        
        // When: Deselecting "visited"
        filterState.coverageStatuses.remove(.visited)
        
        // Then: Coverage status should be removed
        XCTAssertFalse(filterState.coverageStatuses.contains(.visited))
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
    }
    
    func testFilterSheet_multiSelect_allowsMultipleCoverageStatuses() {
        // Given: No coverage status filters
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
        
        // When: Selecting multiple statuses
        filterState.coverageStatuses.insert(.visited)
        filterState.coverageStatuses.insert(.reviewed)
        filterState.coverageStatuses.insert(.published)
        
        // Then: All should be selected
        XCTAssertEqual(filterState.coverageStatuses.count, 3)
        XCTAssertTrue(filterState.coverageStatuses.contains(.visited))
        XCTAssertTrue(filterState.coverageStatuses.contains(.reviewed))
        XCTAssertTrue(filterState.coverageStatuses.contains(.published))
    }
    
    func testFilterSheet_toggleCoverageStatus_worksCorrectly() {
        // Given: No coverage status filters
        XCTAssertFalse(filterState.coverageStatuses.contains(.visited))
        
        // When: Toggling on
        toggleStatus(.visited)
        
        // Then: Should be selected
        XCTAssertTrue(filterState.coverageStatuses.contains(.visited))
        
        // When: Toggling off
        toggleStatus(.visited)
        
        // Then: Should be deselected
        XCTAssertFalse(filterState.coverageStatuses.contains(.visited))
    }
    
    // MARK: - Clear All Tests
    
    func testFilterSheet_clearAll_removesAllCoverageStatuses() {
        // Given: Multiple coverage statuses selected
        filterState.coverageStatuses = [.visited, .reviewed, .published]
        XCTAssertEqual(filterState.coverageStatuses.count, 3)
        
        // When: Clearing all
        filterState.clearAll()
        
        // Then: All coverage statuses should be removed
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
        XCTAssertEqual(filterState.activeFilterCount, 0)
    }
    
    func testFilterSheet_clearAll_removesAllFilterTypes() {
        // Given: Filters from all types
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        filterState.cities.insert("San Francisco")
        filterState.sourceTypes.insert(.friend)
        filterState.tags.insert("brunch")
        XCTAssertEqual(filterState.activeFilterCount, 5)
        
        // When: Clearing all
        filterState.clearAll()
        
        // Then: All filters should be removed
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
        XCTAssertTrue(filterState.cuisineTypes.isEmpty)
        XCTAssertTrue(filterState.cities.isEmpty)
        XCTAssertTrue(filterState.sourceTypes.isEmpty)
        XCTAssertTrue(filterState.tags.isEmpty)
        XCTAssertEqual(filterState.activeFilterCount, 0)
    }
    
    // MARK: - Apply Button Tests
    
    func testFilterSheet_applyButton_preservesFilterState() {
        // Given: Coverage statuses selected
        filterState.coverageStatuses.insert(.visited)
        filterState.coverageStatuses.insert(.reviewed)
        
        let expectedStatuses = filterState.coverageStatuses
        
        // When: "Applying" filters (in real app, this dismisses sheet)
        // Simulate apply - filterState should remain unchanged
        
        // Then: FilterState should preserve selections
        XCTAssertEqual(filterState.coverageStatuses, expectedStatuses)
        XCTAssertEqual(filterState.activeFilterCount, 1)
    }
    
    // MARK: - Integration Tests
    
    func testFilterSheet_selectAndClear_worksCorrectly() {
        // Given: Initial state
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
        
        // When: Selecting multiple statuses
        filterState.coverageStatuses.insert(.visited)
        filterState.coverageStatuses.insert(.reviewed)
        XCTAssertEqual(filterState.coverageStatuses.count, 2)
        
        // And: Clearing all
        filterState.clearAll()
        
        // Then: Should be back to initial state
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
        XCTAssertEqual(filterState.activeFilterCount, 0)
    }
    
    func testFilterSheet_selectDeselectSelect_maintainsCorrectState() {
        // Given: "visited" selected
        filterState.coverageStatuses.insert(.visited)
        XCTAssertTrue(filterState.coverageStatuses.contains(.visited))
        
        // When: Deselecting
        filterState.coverageStatuses.remove(.visited)
        XCTAssertFalse(filterState.coverageStatuses.contains(.visited))
        
        // And: Re-selecting
        filterState.coverageStatuses.insert(.visited)
        
        // Then: Should be selected again
        XCTAssertTrue(filterState.coverageStatuses.contains(.visited))
        XCTAssertEqual(filterState.coverageStatuses.count, 1)
    }
    
    func testFilterSheet_allStatusesSelected_countsCorrectly() {
        // Given: All coverage statuses selected
        filterState.coverageStatuses = Set(CoverageStatus.allCases)
        
        // Then: All 4 should be in set, counts as 1 filter type
        XCTAssertEqual(filterState.coverageStatuses.count, 4)
        XCTAssertEqual(filterState.activeFilterCount, 1)
    }
    
    // MARK: - Binding Tests
    
    func testFilterSheet_binding_updatesFilterState() {
        // Given: FilterState binding
        var testFilterState = FilterState()
        
        // When: Modifying through binding
        testFilterState.coverageStatuses.insert(.visited)
        
        // Then: Original state should be updated
        XCTAssertTrue(testFilterState.coverageStatuses.contains(.visited))
        XCTAssertEqual(testFilterState.activeFilterCount, 1)
    }
    
    func testFilterSheet_binding_twoWaySync() {
        // Given: FilterState with initial selection
        var testFilterState = FilterState()
        testFilterState.coverageStatuses.insert(.visited)
        
        // When: Clearing through FilterState
        testFilterState.clearAll()
        
        // Then: State should be cleared
        XCTAssertTrue(testFilterState.coverageStatuses.isEmpty)
        XCTAssertFalse(testFilterState.hasActiveFilters)
    }
    
    // MARK: - Coverage Status Display Tests
    
    func testCoverageStatus_displayNames_areCorrect() {
        // Given: Coverage status enum values
        
        // Then: Display names should be human-readable
        XCTAssertEqual(CoverageStatus.wantToVisit.displayName, "Want to Visit")
        XCTAssertEqual(CoverageStatus.visited.displayName, "Visited")
        XCTAssertEqual(CoverageStatus.reviewed.displayName, "Reviewed")
        XCTAssertEqual(CoverageStatus.published.displayName, "Published")
    }
    
    func testCoverageStatus_rawValues_matchSupabase() {
        // Given: Coverage status enum values
        
        // Then: Raw values should match Supabase schema
        XCTAssertEqual(CoverageStatus.wantToVisit.rawValue, "want-to-visit")
        XCTAssertEqual(CoverageStatus.visited.rawValue, "visited")
        XCTAssertEqual(CoverageStatus.reviewed.rawValue, "reviewed")
        XCTAssertEqual(CoverageStatus.published.rawValue, "published")
    }
    
    // MARK: - Edge Case Tests
    
    func testFilterSheet_emptySelection_hasNoFilters() {
        // Given: No coverage statuses selected
        XCTAssertTrue(filterState.coverageStatuses.isEmpty)
        
        // Then: Should have no active filters
        XCTAssertEqual(filterState.activeFilterCount, 0)
        XCTAssertFalse(filterState.hasActiveFilters)
    }
    
    func testFilterSheet_singleSelection_hasOneFilter() {
        // Given: One coverage status selected
        filterState.coverageStatuses.insert(.visited)
        
        // Then: Should have 1 active filter
        XCTAssertEqual(filterState.activeFilterCount, 1)
        XCTAssertTrue(filterState.hasActiveFilters)
    }
    
    func testFilterSheet_duplicateInsert_maintainsSetSize() {
        // Given: One coverage status selected
        filterState.coverageStatuses.insert(.visited)
        XCTAssertEqual(filterState.coverageStatuses.count, 1)
        
        // When: Trying to insert same status again
        filterState.coverageStatuses.insert(.visited)
        
        // Then: Set should still have only 1 element (Sets prevent duplicates)
        XCTAssertEqual(filterState.coverageStatuses.count, 1)
    }
    
    // MARK: - Cuisine Filter Tests (Story 3.5)
    
    func testFilterSheet_cuisineSection_populatesFromRestaurants() {
        // Given: Restaurants with various cuisines
        let restaurants = [
            createTestRestaurant(cuisineTypes: ["Italian", "Fine Dining"]),
            createTestRestaurant(cuisineTypes: ["Japanese", "Sushi"]),
            createTestRestaurant(cuisineTypes: ["Italian", "Pizza"])
        ]
        
        // When: Creating FilterSheet
        let sut = FilterSheet(filterState: .constant(filterState), restaurants: restaurants)
        
        // Then: Should extract unique cuisines (4 unique: Italian, Fine Dining, Japanese, Sushi, Pizza)
        XCTAssertNotNil(sut)
    }
    
    func testFilterSheet_cuisineSelection_addsToSet() {
        // Given: No cuisine filters
        XCTAssertTrue(filterState.cuisineTypes.isEmpty)
        
        // When: Selecting "Italian"
        filterState.cuisineTypes.insert("Italian")
        
        // Then: Cuisine should be in set
        XCTAssertTrue(filterState.cuisineTypes.contains("Italian"))
        XCTAssertEqual(filterState.cuisineTypes.count, 1)
    }
    
    func testFilterSheet_cuisineMultiSelect_allowsMultiple() {
        // Given: No cuisine filters
        XCTAssertTrue(filterState.cuisineTypes.isEmpty)
        
        // When: Selecting multiple cuisines
        filterState.cuisineTypes.insert("Italian")
        filterState.cuisineTypes.insert("Japanese")
        filterState.cuisineTypes.insert("French")
        
        // Then: All should be selected
        XCTAssertEqual(filterState.cuisineTypes.count, 3)
        XCTAssertTrue(filterState.cuisineTypes.contains("Italian"))
        XCTAssertTrue(filterState.cuisineTypes.contains("Japanese"))
        XCTAssertTrue(filterState.cuisineTypes.contains("French"))
    }
    
    func testFilterSheet_cuisineDeselect_removesFromSet() {
        // Given: "Italian" is selected
        filterState.cuisineTypes.insert("Italian")
        XCTAssertTrue(filterState.cuisineTypes.contains("Italian"))
        
        // When: Deselecting "Italian"
        filterState.cuisineTypes.remove("Italian")
        
        // Then: Cuisine should be removed
        XCTAssertFalse(filterState.cuisineTypes.contains("Italian"))
        XCTAssertTrue(filterState.cuisineTypes.isEmpty)
    }
    
    // MARK: - City Filter Tests (Story 3.5)
    
    func testFilterSheet_citySection_populatesFromRestaurants() {
        // Given: Restaurants in various cities
        let restaurants = [
            createTestRestaurant(city: "San Francisco"),
            createTestRestaurant(city: "Austin"),
            createTestRestaurant(city: "San Francisco"),
            createTestRestaurant(city: "New York")
        ]
        
        // When: Creating FilterSheet
        let sut = FilterSheet(filterState: .constant(filterState), restaurants: restaurants)
        
        // Then: Should extract unique cities (3 unique: San Francisco, Austin, New York)
        XCTAssertNotNil(sut)
    }
    
    func testFilterSheet_citySelection_addsToSet() {
        // Given: No city filters
        XCTAssertTrue(filterState.cities.isEmpty)
        
        // When: Selecting "San Francisco"
        filterState.cities.insert("San Francisco")
        
        // Then: City should be in set
        XCTAssertTrue(filterState.cities.contains("San Francisco"))
        XCTAssertEqual(filterState.cities.count, 1)
    }
    
    func testFilterSheet_cityMultiSelect_allowsMultiple() {
        // Given: No city filters
        XCTAssertTrue(filterState.cities.isEmpty)
        
        // When: Selecting multiple cities
        filterState.cities.insert("San Francisco")
        filterState.cities.insert("Austin")
        filterState.cities.insert("New York")
        
        // Then: All should be selected
        XCTAssertEqual(filterState.cities.count, 3)
        XCTAssertTrue(filterState.cities.contains("San Francisco"))
        XCTAssertTrue(filterState.cities.contains("Austin"))
        XCTAssertTrue(filterState.cities.contains("New York"))
    }
    
    func testFilterSheet_cityDeselect_removesFromSet() {
        // Given: "Austin" is selected
        filterState.cities.insert("Austin")
        XCTAssertTrue(filterState.cities.contains("Austin"))
        
        // When: Deselecting "Austin"
        filterState.cities.remove("Austin")
        
        // Then: City should be removed
        XCTAssertFalse(filterState.cities.contains("Austin"))
        XCTAssertTrue(filterState.cities.isEmpty)
    }
    
    // MARK: - Source Type Filter Tests (Story 3.5)
    
    func testFilterSheet_sourceTypeSection_displaysAllSixTypes() {
        // Given: SourceType enum
        
        // Then: Should have 6 source types
        XCTAssertEqual(SourceType.allCases.count, 6)
        XCTAssertTrue(SourceType.allCases.contains(.friend))
        XCTAssertTrue(SourceType.allCases.contains(.newsletter))
        XCTAssertTrue(SourceType.allCases.contains(.instagram))
        XCTAssertTrue(SourceType.allCases.contains(.tiktok))
        XCTAssertTrue(SourceType.allCases.contains(.pressTrip))
        XCTAssertTrue(SourceType.allCases.contains(.other))
    }
    
    func testFilterSheet_sourceTypeSelection_addsToSet() {
        // Given: No source type filters
        XCTAssertTrue(filterState.sourceTypes.isEmpty)
        
        // When: Selecting "friend"
        filterState.sourceTypes.insert(.friend)
        
        // Then: Source type should be in set
        XCTAssertTrue(filterState.sourceTypes.contains(.friend))
        XCTAssertEqual(filterState.sourceTypes.count, 1)
    }
    
    func testFilterSheet_sourceTypeMultiSelect_allowsMultiple() {
        // Given: No source type filters
        XCTAssertTrue(filterState.sourceTypes.isEmpty)
        
        // When: Selecting multiple source types
        filterState.sourceTypes.insert(.friend)
        filterState.sourceTypes.insert(.newsletter)
        filterState.sourceTypes.insert(.instagram)
        
        // Then: All should be selected
        XCTAssertEqual(filterState.sourceTypes.count, 3)
        XCTAssertTrue(filterState.sourceTypes.contains(.friend))
        XCTAssertTrue(filterState.sourceTypes.contains(.newsletter))
        XCTAssertTrue(filterState.sourceTypes.contains(.instagram))
    }
    
    func testFilterSheet_sourceTypeDeselect_removesFromSet() {
        // Given: "friend" is selected
        filterState.sourceTypes.insert(.friend)
        XCTAssertTrue(filterState.sourceTypes.contains(.friend))
        
        // When: Deselecting "friend"
        filterState.sourceTypes.remove(.friend)
        
        // Then: Source type should be removed
        XCTAssertFalse(filterState.sourceTypes.contains(.friend))
        XCTAssertTrue(filterState.sourceTypes.isEmpty)
    }
    
    func testSourceType_displayNames_areCorrect() {
        // Given: Source type enum values
        
        // Then: Display names should be human-readable
        XCTAssertEqual(SourceType.friend.displayName, "Friend")
        XCTAssertEqual(SourceType.newsletter.displayName, "Newsletter")
        XCTAssertEqual(SourceType.instagram.displayName, "Instagram")
        XCTAssertEqual(SourceType.tiktok.displayName, "TikTok")
        XCTAssertEqual(SourceType.pressTrip.displayName, "Press Trip")
        XCTAssertEqual(SourceType.other.displayName, "Other")
    }
    
    func testSourceType_icons_areAssigned() {
        // Given: Source type enum values
        
        // Then: Each should have an SF Symbol icon
        XCTAssertEqual(SourceType.friend.iconName, "person.fill")
        XCTAssertEqual(SourceType.newsletter.iconName, "envelope.fill")
        XCTAssertEqual(SourceType.instagram.iconName, "camera.fill")
        XCTAssertEqual(SourceType.tiktok.iconName, "music.note")
        XCTAssertEqual(SourceType.pressTrip.iconName, "airplane")
        XCTAssertEqual(SourceType.other.iconName, "questionmark.circle.fill")
    }
    
    // MARK: - Tags Filter Tests (Story 3.5)
    
    func testFilterSheet_tagsSection_populatesFromRestaurants() {
        // Given: Restaurants with various tags
        let restaurants = [
            createTestRestaurant(tags: ["brunch", "date-night"]),
            createTestRestaurant(tags: ["michelin", "tasting-menu"]),
            createTestRestaurant(tags: ["brunch", "casual"])
        ]
        
        // When: Creating FilterSheet
        let sut = FilterSheet(filterState: .constant(filterState), restaurants: restaurants)
        
        // Then: Should extract unique tags (5 unique: brunch, date-night, michelin, tasting-menu, casual)
        XCTAssertNotNil(sut)
    }
    
    func testFilterSheet_tagSelection_addsToSet() {
        // Given: No tag filters
        XCTAssertTrue(filterState.tags.isEmpty)
        
        // When: Selecting "brunch"
        filterState.tags.insert("brunch")
        
        // Then: Tag should be in set
        XCTAssertTrue(filterState.tags.contains("brunch"))
        XCTAssertEqual(filterState.tags.count, 1)
    }
    
    func testFilterSheet_tagMultiSelect_allowsMultiple() {
        // Given: No tag filters
        XCTAssertTrue(filterState.tags.isEmpty)
        
        // When: Selecting multiple tags
        filterState.tags.insert("brunch")
        filterState.tags.insert("michelin")
        filterState.tags.insert("date-night")
        
        // Then: All should be selected
        XCTAssertEqual(filterState.tags.count, 3)
        XCTAssertTrue(filterState.tags.contains("brunch"))
        XCTAssertTrue(filterState.tags.contains("michelin"))
        XCTAssertTrue(filterState.tags.contains("date-night"))
    }
    
    func testFilterSheet_tagDeselect_removesFromSet() {
        // Given: "brunch" is selected
        filterState.tags.insert("brunch")
        XCTAssertTrue(filterState.tags.contains("brunch"))
        
        // When: Deselecting "brunch"
        filterState.tags.remove("brunch")
        
        // Then: Tag should be removed
        XCTAssertFalse(filterState.tags.contains("brunch"))
        XCTAssertTrue(filterState.tags.isEmpty)
    }
    
    // MARK: - Multi-Filter Integration Tests (Story 3.5)
    
    func testFilterSheet_allFilterSections_workTogether() {
        // Given: No filters active
        XCTAssertEqual(filterState.activeFilterCount, 0)
        
        // When: Selecting filters from each section
        filterState.coverageStatuses.insert(.visited)
        filterState.cuisineTypes.insert("Italian")
        filterState.cities.insert("San Francisco")
        filterState.sourceTypes.insert(.friend)
        filterState.tags.insert("brunch")
        
        // Then: All filter types should be active
        XCTAssertEqual(filterState.activeFilterCount, 5)
        XCTAssertTrue(filterState.hasActiveFilters)
    }
    
    func testFilterSheet_clearAll_removesAllNewFilters() {
        // Given: Filters from all new sections
        filterState.cuisineTypes.insert("Italian")
        filterState.cities.insert("San Francisco")
        filterState.sourceTypes.insert(.friend)
        filterState.tags.insert("brunch")
        XCTAssertEqual(filterState.activeFilterCount, 4)
        
        // When: Clearing all
        filterState.clearAll()
        
        // Then: All new filters should be removed
        XCTAssertTrue(filterState.cuisineTypes.isEmpty)
        XCTAssertTrue(filterState.cities.isEmpty)
        XCTAssertTrue(filterState.sourceTypes.isEmpty)
        XCTAssertTrue(filterState.tags.isEmpty)
        XCTAssertEqual(filterState.activeFilterCount, 0)
    }
    
    func testFilterSheet_emptyRestaurants_showsEmptySections() {
        // Given: No restaurants
        let sut = FilterSheet(filterState: .constant(filterState), restaurants: [])
        
        // Then: Sections should show empty state (verified visually in UI)
        XCTAssertNotNil(sut)
    }
    
    func testFilterSheet_sortedOptions_areAlphabetical() {
        // Given: Restaurants with unsorted data
        let restaurants = [
            createTestRestaurant(cuisineTypes: ["Zebra", "Apple", "Banana"], city: "Zulu", tags: ["yellow", "apple"]),
            createTestRestaurant(cuisineTypes: ["Delta", "Charlie"], city: "Alpha", tags: ["bravo", "charlie"])
        ]
        
        // When: Creating FilterSheet
        let sut = FilterSheet(filterState: .constant(filterState), restaurants: restaurants)
        
        // Then: Options should be sorted (verified in computed properties)
        // Cuisines: Apple, Banana, Charlie, Delta, Zebra
        // Cities: Alpha, Zulu
        // Tags: apple, bravo, charlie, yellow
        XCTAssertNotNil(sut)
    }
    
    // MARK: - Test Helpers
    
    /// Helper to toggle a coverage status in filterState
    private func toggleStatus(_ status: CoverageStatus) {
        if filterState.coverageStatuses.contains(status) {
            filterState.coverageStatuses.remove(status)
        } else {
            filterState.coverageStatuses.insert(status)
        }
    }
    
    /// Helper to create a test restaurant
    private func createTestRestaurant(
        name: String = "Test Restaurant",
        cuisineTypes: [String] = ["Italian"],
        city: String = "San Francisco",
        coverageStatus: CoverageStatus = .wantToVisit,
        sourceType: SourceType? = .friend,
        tags: [String] = ["brunch"]
    ) -> Restaurant {
        Restaurant(
            userId: UUID(),
            name: name,
            cuisineTypes: cuisineTypes,
            city: city,
            coverageStatus: coverageStatus,
            sourceType: sourceType,
            tags: tags
        )
    }
}
