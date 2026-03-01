//
//  RestaurantSortOptionTests.swift
//  CularisTests
//
//  Unit tests for RestaurantSortOption enum and sort logic
//

import XCTest
@testable import Cularis

@MainActor
final class RestaurantSortOptionTests: XCTestCase {
    
    // MARK: - Display Names
    
    func testDisplayNames() {
        XCTAssertEqual(RestaurantSortOption.dateSavedNewest.displayName, "Date Saved (Newest)")
        XCTAssertEqual(RestaurantSortOption.dateSavedOldest.displayName, "Date Saved (Oldest)")
        XCTAssertEqual(RestaurantSortOption.nameAscending.displayName, "Name (A-Z)")
        XCTAssertEqual(RestaurantSortOption.nameDescending.displayName, "Name (Z-A)")
        XCTAssertEqual(RestaurantSortOption.coverageStatus.displayName, "Coverage Status")
    }
    
    func testShortLabels() {
        XCTAssertEqual(RestaurantSortOption.dateSavedNewest.shortLabel, "Newest")
        XCTAssertEqual(RestaurantSortOption.dateSavedOldest.shortLabel, "Oldest")
        XCTAssertEqual(RestaurantSortOption.nameAscending.shortLabel, "A-Z")
        XCTAssertEqual(RestaurantSortOption.nameDescending.shortLabel, "Z-A")
        XCTAssertEqual(RestaurantSortOption.coverageStatus.shortLabel, "Status")
    }
    
    // MARK: - Sort by Date Saved (Newest)
    
    func testSortByDateSavedNewest() {
        let oldDate = Date(timeIntervalSince1970: 1000)
        let midDate = Date(timeIntervalSince1970: 2000)
        let newDate = Date(timeIntervalSince1970: 3000)
        
        let r1 = createRestaurant(name: "Restaurant 1", dateSaved: oldDate)
        let r2 = createRestaurant(name: "Restaurant 2", dateSaved: newDate)
        let r3 = createRestaurant(name: "Restaurant 3", dateSaved: midDate)
        
        let unsorted = [r1, r2, r3]
        let sorted = RestaurantSortOption.dateSavedNewest.sort(unsorted)
        
        XCTAssertEqual(sorted[0].name, "Restaurant 2", "Newest should be first")
        XCTAssertEqual(sorted[1].name, "Restaurant 3", "Mid date should be second")
        XCTAssertEqual(sorted[2].name, "Restaurant 1", "Oldest should be last")
    }
    
    // MARK: - Sort by Date Saved (Oldest)
    
    func testSortByDateSavedOldest() {
        let oldDate = Date(timeIntervalSince1970: 1000)
        let midDate = Date(timeIntervalSince1970: 2000)
        let newDate = Date(timeIntervalSince1970: 3000)
        
        let r1 = createRestaurant(name: "Restaurant 1", dateSaved: newDate)
        let r2 = createRestaurant(name: "Restaurant 2", dateSaved: oldDate)
        let r3 = createRestaurant(name: "Restaurant 3", dateSaved: midDate)
        
        let unsorted = [r1, r2, r3]
        let sorted = RestaurantSortOption.dateSavedOldest.sort(unsorted)
        
        XCTAssertEqual(sorted[0].name, "Restaurant 2", "Oldest should be first")
        XCTAssertEqual(sorted[1].name, "Restaurant 3", "Mid date should be second")
        XCTAssertEqual(sorted[2].name, "Restaurant 1", "Newest should be last")
    }
    
    // MARK: - Sort by Name (A-Z)
    
    func testSortByNameAscending() {
        let r1 = createRestaurant(name: "Zuni Café")
        let r2 = createRestaurant(name: "Chez Panisse")
        let r3 = createRestaurant(name: "Tartine Bakery")
        
        let unsorted = [r1, r2, r3]
        let sorted = RestaurantSortOption.nameAscending.sort(unsorted)
        
        XCTAssertEqual(sorted[0].name, "Chez Panisse")
        XCTAssertEqual(sorted[1].name, "Tartine Bakery")
        XCTAssertEqual(sorted[2].name, "Zuni Café")
    }
    
    func testSortByNameAscendingHandlesAccents() {
        // Test localized string comparison (café before cafe in French locale)
        let r1 = createRestaurant(name: "Café Rouge")
        let r2 = createRestaurant(name: "Caffe Trieste")
        let r3 = createRestaurant(name: "Bar Tartine")
        
        let unsorted = [r1, r2, r3]
        let sorted = RestaurantSortOption.nameAscending.sort(unsorted)
        
        // localizedStandardCompare handles diacritics correctly
        XCTAssertEqual(sorted[0].name, "Bar Tartine")
        XCTAssertTrue(sorted[1].name == "Café Rouge" || sorted[1].name == "Caffe Trieste")
        XCTAssertTrue(sorted[2].name == "Café Rouge" || sorted[2].name == "Caffe Trieste")
    }
    
    func testSortByNameAscendingCaseInsensitive() {
        let r1 = createRestaurant(name: "zuni café")
        let r2 = createRestaurant(name: "Chez Panisse")
        let r3 = createRestaurant(name: "TARTINE BAKERY")
        
        let unsorted = [r1, r2, r3]
        let sorted = RestaurantSortOption.nameAscending.sort(unsorted)
        
        // localizedStandardCompare is case-insensitive
        XCTAssertEqual(sorted[0].name, "Chez Panisse")
        XCTAssertEqual(sorted[1].name, "TARTINE BAKERY")
        XCTAssertEqual(sorted[2].name, "zuni café")
    }
    
    // MARK: - Sort by Name (Z-A)
    
    func testSortByNameDescending() {
        let r1 = createRestaurant(name: "Chez Panisse")
        let r2 = createRestaurant(name: "Tartine Bakery")
        let r3 = createRestaurant(name: "Zuni Café")
        
        let unsorted = [r1, r2, r3]
        let sorted = RestaurantSortOption.nameDescending.sort(unsorted)
        
        XCTAssertEqual(sorted[0].name, "Zuni Café")
        XCTAssertEqual(sorted[1].name, "Tartine Bakery")
        XCTAssertEqual(sorted[2].name, "Chez Panisse")
    }
    
    // MARK: - Sort by Coverage Status
    
    func testSortByCoverageStatus() {
        // Custom order: want-to-visit, visited, reviewed, published
        let r1 = createRestaurant(name: "Published Restaurant", coverageStatus: .published)
        let r2 = createRestaurant(name: "Want to Visit Restaurant", coverageStatus: .wantToVisit)
        let r3 = createRestaurant(name: "Reviewed Restaurant", coverageStatus: .reviewed)
        let r4 = createRestaurant(name: "Visited Restaurant", coverageStatus: .visited)
        
        let unsorted = [r1, r2, r3, r4]
        let sorted = RestaurantSortOption.coverageStatus.sort(unsorted)
        
        XCTAssertEqual(sorted[0].coverageStatus, .wantToVisit, "Want to Visit should be first")
        XCTAssertEqual(sorted[1].coverageStatus, .visited, "Visited should be second")
        XCTAssertEqual(sorted[2].coverageStatus, .reviewed, "Reviewed should be third")
        XCTAssertEqual(sorted[3].coverageStatus, .published, "Published should be last")
    }
    
    func testSortByCoverageStatusSecondarySort() {
        // When status is the same, should sort by name (A-Z)
        let r1 = createRestaurant(name: "Zuni Café", coverageStatus: .visited)
        let r2 = createRestaurant(name: "Chez Panisse", coverageStatus: .visited)
        let r3 = createRestaurant(name: "Tartine Bakery", coverageStatus: .visited)
        
        let unsorted = [r1, r2, r3]
        let sorted = RestaurantSortOption.coverageStatus.sort(unsorted)
        
        XCTAssertEqual(sorted[0].name, "Chez Panisse", "Should be alphabetically first")
        XCTAssertEqual(sorted[1].name, "Tartine Bakery", "Should be alphabetically second")
        XCTAssertEqual(sorted[2].name, "Zuni Café", "Should be alphabetically third")
    }
    
    func testSortByCoverageStatusMixedWithSecondarySort() {
        // Test both primary (status) and secondary (name) sorting
        let r1 = createRestaurant(name: "Zuni Café", coverageStatus: .published)
        let r2 = createRestaurant(name: "Chez Panisse", coverageStatus: .wantToVisit)
        let r3 = createRestaurant(name: "State Bird Provisions", coverageStatus: .visited)
        let r4 = createRestaurant(name: "Tartine Bakery", coverageStatus: .visited)
        let r5 = createRestaurant(name: "Nopa", coverageStatus: .wantToVisit)
        
        let unsorted = [r1, r2, r3, r4, r5]
        let sorted = RestaurantSortOption.coverageStatus.sort(unsorted)
        
        // Want to Visit (alphabetical)
        XCTAssertEqual(sorted[0].name, "Chez Panisse")
        XCTAssertEqual(sorted[0].coverageStatus, .wantToVisit)
        XCTAssertEqual(sorted[1].name, "Nopa")
        XCTAssertEqual(sorted[1].coverageStatus, .wantToVisit)
        
        // Visited (alphabetical)
        XCTAssertEqual(sorted[2].name, "State Bird Provisions")
        XCTAssertEqual(sorted[2].coverageStatus, .visited)
        XCTAssertEqual(sorted[3].name, "Tartine Bakery")
        XCTAssertEqual(sorted[3].coverageStatus, .visited)
        
        // Published
        XCTAssertEqual(sorted[4].name, "Zuni Café")
        XCTAssertEqual(sorted[4].coverageStatus, .published)
    }
    
    // MARK: - Empty Array
    
    func testSortEmptyArray() {
        let emptyArray: [Restaurant] = []
        
        XCTAssertEqual(RestaurantSortOption.dateSavedNewest.sort(emptyArray).count, 0)
        XCTAssertEqual(RestaurantSortOption.dateSavedOldest.sort(emptyArray).count, 0)
        XCTAssertEqual(RestaurantSortOption.nameAscending.sort(emptyArray).count, 0)
        XCTAssertEqual(RestaurantSortOption.nameDescending.sort(emptyArray).count, 0)
        XCTAssertEqual(RestaurantSortOption.coverageStatus.sort(emptyArray).count, 0)
    }
    
    // MARK: - Single Item Array
    
    func testSortSingleItem() {
        let restaurant = createRestaurant(name: "Single Restaurant")
        let singleItemArray = [restaurant]
        
        XCTAssertEqual(RestaurantSortOption.dateSavedNewest.sort(singleItemArray).count, 1)
        XCTAssertEqual(RestaurantSortOption.dateSavedOldest.sort(singleItemArray).count, 1)
        XCTAssertEqual(RestaurantSortOption.nameAscending.sort(singleItemArray).count, 1)
        XCTAssertEqual(RestaurantSortOption.nameDescending.sort(singleItemArray).count, 1)
        XCTAssertEqual(RestaurantSortOption.coverageStatus.sort(singleItemArray).count, 1)
    }
    
    // MARK: - Large Dataset Performance
    
    func testSortLargeDataset() {
        // Test with 1000 restaurants (realistic for pro users)
        var restaurants: [Restaurant] = []
        
        for i in 0..<1000 {
            let restaurant = createRestaurant(
                name: "Restaurant \(i)",
                dateSaved: Date(timeIntervalSince1970: Double(arc4random_uniform(100000))),
                coverageStatus: CoverageStatus.allCases.randomElement() ?? .wantToVisit
            )
            restaurants.append(restaurant)
        }
        
        measure {
            _ = RestaurantSortOption.dateSavedNewest.sort(restaurants)
        }
        
        // Should complete in reasonable time (< 0.1s for 1000 items)
    }
    
    // MARK: - Identifiable Conformance
    
    func testIdentifiableConformance() {
        XCTAssertEqual(RestaurantSortOption.dateSavedNewest.id, "date-saved-newest")
        XCTAssertEqual(RestaurantSortOption.dateSavedOldest.id, "date-saved-oldest")
        XCTAssertEqual(RestaurantSortOption.nameAscending.id, "name-a-z")
        XCTAssertEqual(RestaurantSortOption.nameDescending.id, "name-z-a")
        XCTAssertEqual(RestaurantSortOption.coverageStatus.id, "coverage-status")
    }
    
    // MARK: - CaseIterable
    
    func testCaseIterableContainsAllOptions() {
        let allCases = RestaurantSortOption.allCases
        
        XCTAssertEqual(allCases.count, 5, "Should have exactly 5 sort options")
        XCTAssertTrue(allCases.contains(.dateSavedNewest))
        XCTAssertTrue(allCases.contains(.dateSavedOldest))
        XCTAssertTrue(allCases.contains(.nameAscending))
        XCTAssertTrue(allCases.contains(.nameDescending))
        XCTAssertTrue(allCases.contains(.coverageStatus))
    }
    
    // MARK: - Helpers
    
    private func createRestaurant(
        name: String,
        dateSaved: Date = Date(),
        coverageStatus: CoverageStatus = .wantToVisit
    ) -> Restaurant {
        Restaurant(
            userId: UUID(),
            name: name,
            city: "San Francisco",
            coverageStatus: coverageStatus,
            dateSaved: dateSaved
        )
    }
}
