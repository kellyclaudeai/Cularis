//
//  RestaurantSortOption.swift
//  Cularis
//
//  Sort options for restaurant list with comparator logic
//

import Foundation

/// Sort options for restaurant list matching UX design specification
enum RestaurantSortOption: String, CaseIterable, Identifiable {
    case dateSavedNewest = "date-saved-newest"
    case dateSavedOldest = "date-saved-oldest"
    case nameAscending = "name-a-z"
    case nameDescending = "name-z-a"
    case coverageStatus = "coverage-status"
    
    var id: String { rawValue }
    
    /// Display name shown in sort menu
    var displayName: String {
        switch self {
        case .dateSavedNewest:
            return "Date Saved (Newest)"
        case .dateSavedOldest:
            return "Date Saved (Oldest)"
        case .nameAscending:
            return "Name (A-Z)"
        case .nameDescending:
            return "Name (Z-A)"
        case .coverageStatus:
            return "Coverage Status"
        }
    }
    
    /// Short label for toolbar button
    var shortLabel: String {
        switch self {
        case .dateSavedNewest:
            return "Newest"
        case .dateSavedOldest:
            return "Oldest"
        case .nameAscending:
            return "A-Z"
        case .nameDescending:
            return "Z-A"
        case .coverageStatus:
            return "Status"
        }
    }
    
    /// Sort comparator for Restaurant array
    /// Returns true if lhs should come before rhs
    func comparator(_ lhs: Restaurant, _ rhs: Restaurant) -> Bool {
        switch self {
        case .dateSavedNewest:
            return lhs.dateSaved > rhs.dateSaved
        
        case .dateSavedOldest:
            return lhs.dateSaved < rhs.dateSaved
        
        case .nameAscending:
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        
        case .nameDescending:
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedDescending
        
        case .coverageStatus:
            // Custom order: want-to-visit, visited, reviewed, published
            let order: [CoverageStatus] = [.wantToVisit, .visited, .reviewed, .published]
            let lhsIndex = order.firstIndex(of: lhs.coverageStatus) ?? 999
            let rhsIndex = order.firstIndex(of: rhs.coverageStatus) ?? 999
            
            if lhsIndex != rhsIndex {
                return lhsIndex < rhsIndex
            }
            
            // Secondary sort by name (A-Z) if same status
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }
    
    /// Apply sort to restaurant array
    func sort(_ restaurants: [Restaurant]) -> [Restaurant] {
        restaurants.sorted(by: comparator)
    }
}
