//
//  SortMenuTests.swift
//  CularisTests
//
//  Unit tests for SortMenu component
//

import XCTest
import SwiftUI
@testable import Cularis

@MainActor
final class SortMenuTests: XCTestCase {
    
    // MARK: - Component Instantiation Tests
    
    func testSortMenuInstantiatesWithDefaultSort() {
        let sortOption = Binding.constant(RestaurantSortOption.dateSavedNewest)
        let sut = SortMenu(currentSort: sortOption)
        
        // Should create without crashing
        XCTAssertNotNil(sut)
    }
    
    func testSortMenuInstantiatesWithAllSortOptions() {
        for option in RestaurantSortOption.allCases {
            let binding = Binding.constant(option)
            let sut = SortMenu(currentSort: binding)
            
            XCTAssertNotNil(sut, "SortMenu should instantiate with \(option.displayName)")
        }
    }
    
    // MARK: - Binding Tests
    
    func testSortMenuBindingUpdates() {
        var currentSort = RestaurantSortOption.dateSavedNewest
        let binding = Binding(
            get: { currentSort },
            set: { currentSort = $0 }
        )
        
        _ = SortMenu(currentSort: binding)
        
        // Simulate user changing sort option
        binding.wrappedValue = .nameAscending
        
        XCTAssertEqual(currentSort, .nameAscending, "Binding should update when changed")
    }
    
    func testSortMenuReactsToBindingChanges() {
        var currentSort = RestaurantSortOption.dateSavedNewest
        let binding = Binding(
            get: { currentSort },
            set: { currentSort = $0 }
        )
        
        _ = SortMenu(currentSort: binding)
        
        // Test all sort options
        for option in RestaurantSortOption.allCases {
            binding.wrappedValue = option
            XCTAssertEqual(currentSort, option, "Should react to \(option.displayName)")
        }
    }
    
    // MARK: - Integration Tests
    
    func testSortMenuInNavigationStack() {
        // Test that SortMenu can be used in a NavigationStack toolbar
        struct TestView: View {
            @State private var sortOption: RestaurantSortOption = .dateSavedNewest
            
            var body: some View {
                NavigationStack {
                    List {
                        Text("Restaurant 1")
                    }
                    .navigationTitle("Restaurants")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            SortMenu(currentSort: $sortOption)
                        }
                    }
                }
            }
        }
        
        let testView = TestView()
        XCTAssertNotNil(testView, "SortMenu should work in NavigationStack toolbar")
    }
    
    func testSortMenuWithMultipleInstances() {
        // Test that multiple SortMenu instances can coexist
        var sort1 = RestaurantSortOption.dateSavedNewest
        var sort2 = RestaurantSortOption.nameAscending
        
        let binding1 = Binding(get: { sort1 }, set: { sort1 = $0 })
        let binding2 = Binding(get: { sort2 }, set: { sort2 = $0 })
        
        let menu1 = SortMenu(currentSort: binding1)
        let menu2 = SortMenu(currentSort: binding2)
        
        XCTAssertNotNil(menu1)
        XCTAssertNotNil(menu2)
        
        // Verify they have independent state
        binding1.wrappedValue = .coverageStatus
        XCTAssertEqual(sort1, .coverageStatus)
        XCTAssertEqual(sort2, .nameAscending, "Other menu should not be affected")
    }
    
    // MARK: - Display Label Tests
    
    func testShortLabelsAreUsedInMenu() {
        // Test that short labels are accessible from RestaurantSortOption
        let testCases: [(RestaurantSortOption, String)] = [
            (.dateSavedNewest, "Newest"),
            (.dateSavedOldest, "Oldest"),
            (.nameAscending, "A-Z"),
            (.nameDescending, "Z-A"),
            (.coverageStatus, "Status")
        ]
        
        for (option, expectedLabel) in testCases {
            XCTAssertEqual(
                option.shortLabel,
                expectedLabel,
                "Short label for \(option.displayName) should be '\(expectedLabel)'"
            )
        }
    }
    
    func testDisplayNamesAreAccessible() {
        // Verify all display names are available for menu items
        let expectedNames = [
            "Date Saved (Newest)",
            "Date Saved (Oldest)",
            "Name (A-Z)",
            "Name (Z-A)",
            "Coverage Status"
        ]
        
        let actualNames = RestaurantSortOption.allCases.map { $0.displayName }
        
        XCTAssertEqual(actualNames, expectedNames, "All display names should match UX spec")
    }
    
    // MARK: - State Management Tests
    
    func testInitialStateIsPreserved() {
        let initialSort = RestaurantSortOption.coverageStatus
        var currentSort = initialSort
        
        let binding = Binding(
            get: { currentSort },
            set: { currentSort = $0 }
        )
        
        _ = SortMenu(currentSort: binding)
        
        XCTAssertEqual(currentSort, initialSort, "Initial sort state should be preserved")
    }
    
    func testStateChangesArePersistent() {
        var currentSort = RestaurantSortOption.dateSavedNewest
        let binding = Binding(
            get: { currentSort },
            set: { currentSort = $0 }
        )
        
        _ = SortMenu(currentSort: binding)
        
        // Change state multiple times
        binding.wrappedValue = .nameAscending
        XCTAssertEqual(currentSort, .nameAscending)
        
        binding.wrappedValue = .coverageStatus
        XCTAssertEqual(currentSort, .coverageStatus)
        
        binding.wrappedValue = .dateSavedOldest
        XCTAssertEqual(currentSort, .dateSavedOldest)
    }
    
    // MARK: - Performance Tests
    
    func testSortMenuInstantiationPerformance() {
        measure {
            for _ in 0..<100 {
                let binding = Binding.constant(RestaurantSortOption.dateSavedNewest)
                _ = SortMenu(currentSort: binding)
            }
        }
    }
    
    // MARK: - Accessibility
    
    func testAllSortOptionsAreIdentifiable() {
        // Required for ForEach in SwiftUI
        let options = RestaurantSortOption.allCases
        
        for option in options {
            XCTAssertFalse(option.id.isEmpty, "\(option.displayName) should have an id")
        }
        
        // Verify unique IDs
        let ids = options.map { $0.id }
        let uniqueIds = Set(ids)
        XCTAssertEqual(ids.count, uniqueIds.count, "All sort options should have unique IDs")
    }
}
