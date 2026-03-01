//
//  FilterState.swift
//  Cularis
//
//  Model for tracking active filters across restaurant list
//  Story 3.3: Filter Button & Active Count Badge
//

import Foundation
import SwiftUI

/// Observable model tracking active filters for restaurant list
@Observable
final class FilterState {
    // MARK: - Filter Properties
    
    /// Active coverage status filters (empty = all)
    var coverageStatuses: Set<CoverageStatus> = []
    
    /// Active cuisine type filters (empty = all)
    var cuisineTypes: Set<String> = []
    
    /// Active city filters (empty = all)
    var cities: Set<String> = []
    
    /// Active source type filters (empty = all)
    var sourceTypes: Set<SourceType> = []
    
    /// Active tag filters (empty = all)
    var tags: Set<String> = []
    
    // MARK: - Computed Properties
    
    /// Total number of active filter types
    /// Returns count of filter categories with active selections (1-5)
    var activeFilterCount: Int {
        var count = 0
        
        if !coverageStatuses.isEmpty {
            count += 1
        }
        if !cuisineTypes.isEmpty {
            count += 1
        }
        if !cities.isEmpty {
            count += 1
        }
        if !sourceTypes.isEmpty {
            count += 1
        }
        if !tags.isEmpty {
            count += 1
        }
        
        return count
    }
    
    /// Whether any filters are currently active
    var hasActiveFilters: Bool {
        activeFilterCount > 0
    }
    
    // MARK: - Filter Operations
    
    /// Clear all active filters
    func clearAll() {
        coverageStatuses.removeAll()
        cuisineTypes.removeAll()
        cities.removeAll()
        sourceTypes.removeAll()
        tags.removeAll()
    }
    
    /// Check if a restaurant matches current filter criteria
    /// - Parameter restaurant: Restaurant to evaluate
    /// - Returns: True if restaurant matches all active filters (OR within category, AND between categories)
    func matches(_ restaurant: Restaurant) -> Bool {
        // If no filters active, all restaurants match
        if !hasActiveFilters {
            return true
        }
        
        // Check coverage status (OR within category)
        if !coverageStatuses.isEmpty && !coverageStatuses.contains(restaurant.coverageStatus) {
            return false
        }
        
        // Check cuisine types (OR within category - restaurant must have at least one matching cuisine)
        if !cuisineTypes.isEmpty {
            let hasMatchingCuisine = restaurant.cuisineTypes.contains { cuisineTypes.contains($0) }
            if !hasMatchingCuisine {
                return false
            }
        }
        
        // Check city (OR within category)
        if !cities.isEmpty && !cities.contains(restaurant.city) {
            return false
        }
        
        // Check source type (OR within category)
        if !sourceTypes.isEmpty {
            if let sourceType = restaurant.sourceType {
                if !sourceTypes.contains(sourceType) {
                    return false
                }
            } else {
                return false // Filter active but restaurant has no source
            }
        }
        
        // Check tags (OR within category - restaurant must have at least one matching tag)
        if !tags.isEmpty {
            let hasMatchingTag = restaurant.tags.contains { tags.contains($0) }
            if !hasMatchingTag {
                return false
            }
        }
        
        return true
    }
}
