//
//  RestaurantSearchBar.swift
//  Cularis
//
//  Search bar component with real-time filtering for restaurant list
//  Story 3.1: Search Bar UI
//

import SwiftUI

/// Search bar component for filtering restaurant lists
/// 
/// This component provides a search interface using SwiftUI's `.searchable()` modifier
/// with real-time text binding and automatic clear button support.
///
/// Usage:
/// ```swift
/// @State private var searchText = ""
/// 
/// NavigationStack {
///     RestaurantListView(searchText: searchText)
///         .searchable(
///             text: $searchText,
///             prompt: RestaurantSearchBar.defaultPrompt
///         )
/// }
/// ```
struct RestaurantSearchBar {
    // MARK: - Constants
    
    /// Default placeholder text for the search bar
    static let defaultPrompt = "Search restaurants, notes, tags"
    
    // MARK: - Search Filtering
    
    /// Filters restaurants based on search text
    /// - Parameters:
    ///   - restaurants: Array of restaurants to filter
    ///   - searchText: Current search query text
    /// - Returns: Filtered array of restaurants matching the search query
    static func filterRestaurants(_ restaurants: [Restaurant], searchText: String) -> [Restaurant] {
        guard !searchText.isEmpty else {
            return restaurants
        }
        
        let lowercasedQuery = searchText.lowercased()
        
        return restaurants.filter { restaurant in
            // Search in restaurant name
            if restaurant.name.lowercased().contains(lowercasedQuery) {
                return true
            }
            
            // Search in cuisine types
            if restaurant.cuisineTypes.contains(where: { $0.lowercased().contains(lowercasedQuery) }) {
                return true
            }
            
            // Search in neighborhood
            if let neighborhood = restaurant.neighborhood,
               neighborhood.lowercased().contains(lowercasedQuery) {
                return true
            }
            
            // Search in city
            if restaurant.city.lowercased().contains(lowercasedQuery) {
                return true
            }
            
            // Search in editorial notes
            if let notes = restaurant.editorialNotes,
               notes.lowercased().contains(lowercasedQuery) {
                return true
            }
            
            // Search in tags
            if restaurant.tags.contains(where: { $0.lowercased().contains(lowercasedQuery) }) {
                return true
            }
            
            // Search in source detail
            if let sourceDetail = restaurant.sourceDetail,
               sourceDetail.lowercased().contains(lowercasedQuery) {
                return true
            }
            
            return false
        }
    }
}

// MARK: - Preview Helper View

/// Example view demonstrating RestaurantSearchBar integration
struct RestaurantSearchBarExample: View {
    @State private var searchText = ""
    @State private var restaurants: [Restaurant] = []
    
    var filteredRestaurants: [Restaurant] {
        RestaurantSearchBar.filterRestaurants(restaurants, searchText: searchText)
    }
    
    var body: some View {
        NavigationStack {
            List(filteredRestaurants) { restaurant in
                VStack(alignment: .leading, spacing: 4) {
                    Text(restaurant.name)
                        .font(.headline)
                    
                    HStack {
                        Text(restaurant.cuisineTypes.joined(separator: ", "))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        if let neighborhood = restaurant.neighborhood {
                            Text("·")
                                .foregroundStyle(.secondary)
                            Text("\(neighborhood), \(restaurant.city)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("·")
                                .foregroundStyle(.secondary)
                            Text(restaurant.city)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Restaurants")
            .searchable(
                text: $searchText,
                prompt: RestaurantSearchBar.defaultPrompt
            )
            .overlay {
                if filteredRestaurants.isEmpty && !searchText.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else if restaurants.isEmpty {
                    ContentUnavailableView(
                        "No restaurants yet",
                        systemImage: "fork.knife",
                        description: Text("Tap + to add your first spot")
                    )
                }
            }
        }
    }
}

#Preview("Empty State") {
    RestaurantSearchBarExample()
}

#Preview("With Sample Data") {
    let example = RestaurantSearchBarExample()
    let sampleUserId = UUID()
    
    // Add sample restaurants
    example.restaurants = [
        Restaurant(
            userId: sampleUserId,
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
            userId: sampleUserId,
            name: "Tartine Bakery",
            cuisineTypes: ["Bakery", "Breakfast"],
            neighborhood: "Mission",
            city: "San Francisco",
            coverageStatus: .visited,
            sourceType: .friend,
            sourceDetail: "Sarah",
            tags: ["brunch", "bakery"]
        ),
        Restaurant(
            userId: sampleUserId,
            name: "State Bird Provisions",
            cuisineTypes: ["American", "Small Plates"],
            neighborhood: "Western Addition",
            city: "San Francisco",
            coverageStatus: .wantToVisit,
            sourceType: .instagram,
            sourceDetail: "@sfeats",
            tags: ["trendy"]
        )
    ]
    
    return example
}
