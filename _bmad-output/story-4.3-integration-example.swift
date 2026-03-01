//
//  Story 4.3 Integration Example
//  RestaurantRowView with SourceIconView
//
//  This file demonstrates how to integrate the SourceIconView component
//  into restaurant list rows. Copy the relevant parts to your actual views.
//

import SwiftUI

// MARK: - Example: Restaurant Row with Source Icon

/// Example restaurant row component with source icon integration
struct RestaurantRowExample: View {
    let restaurant: Restaurant
    
    var body: some View {
        HStack(spacing: 12) {
            // Source icon (Story 4.3)
            if let sourceType = restaurant.sourceType {
                SourceIconView(sourceType: sourceType)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(restaurant.name)
                    .font(.headline)
                
                HStack(spacing: 4) {
                    Text(restaurant.cuisineTypes.joined(separator: ", "))
                    Text("·")
                    if let neighborhood = restaurant.neighborhood {
                        Text("\(neighborhood), \(restaurant.city)")
                    } else {
                        Text(restaurant.city)
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Coverage status badge (optional)
            Text(restaurant.coverageStatus.displayName)
                .font(.caption2)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.secondary.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Example: Compact Row with Icon Leading

/// Compact row variant with icon at the leading edge
struct CompactRestaurantRow: View {
    let restaurant: Restaurant
    
    var body: some View {
        HStack(spacing: 10) {
            // Icon leading
            if let sourceType = restaurant.sourceType {
                SourceIconView(sourceType: sourceType, size: 14)
            }
            
            Text(restaurant.name)
                .font(.body)
            
            Spacer()
            
            Text(restaurant.city)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Example: Detail Row with Icon + Label

/// Row with icon and source label inline
struct DetailedSourceRow: View {
    let restaurant: Restaurant
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(restaurant.name)
                .font(.title2)
                .fontWeight(.bold)
            
            // Source attribution with icon
            if let sourceType = restaurant.sourceType {
                HStack(spacing: 6) {
                    SourceIconView(sourceType: sourceType, size: 16)
                    Text(sourceType.displayName)
                        .font(.subheadline)
                    
                    if let detail = restaurant.sourceDetail {
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text(detail)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Text(restaurant.city)
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Example: Restaurant List View

/// Full list view example with integrated source icons
struct RestaurantListWithIconsExample: View {
    @Query private var restaurants: [Restaurant]
    @State private var searchText = ""
    
    var filteredRestaurants: [Restaurant] {
        RestaurantSearchBar.filterRestaurants(restaurants, searchText: searchText)
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredRestaurants) { restaurant in
                    NavigationLink {
                        // Restaurant detail view
                        Text(restaurant.name)
                    } label: {
                        RestaurantRowExample(restaurant: restaurant)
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
                }
            }
        }
    }
}

// MARK: - Example: Grouped by Source Type

/// List grouped by source type with section headers
struct GroupedBySourceExample: View {
    @Query private var restaurants: [Restaurant]
    
    var restaurantsBySource: [(SourceType?, [Restaurant])] {
        Dictionary(grouping: restaurants) { $0.sourceType }
            .sorted { ($0.key?.displayName ?? "Unknown") < ($1.key?.displayName ?? "Unknown") }
    }
    
    var body: some View {
        List {
            ForEach(restaurantsBySource, id: \.0?.rawValue) { sourceType, restaurantGroup in
                Section {
                    ForEach(restaurantGroup) { restaurant in
                        RestaurantRowExample(restaurant: restaurant)
                    }
                } header: {
                    if let sourceType = sourceType {
                        HStack(spacing: 8) {
                            SourceIconView(sourceType: sourceType, size: 18)
                            Text(sourceType.displayName)
                                .font(.headline)
                        }
                    } else {
                        Text("Unknown Source")
                            .font(.headline)
                    }
                }
            }
        }
        .navigationTitle("By Source")
    }
}

// MARK: - Previews

#Preview("Restaurant Row with Icon") {
    List {
        RestaurantRowExample(
            restaurant: Restaurant(
                userId: UUID(),
                name: "Chez Panisse",
                cuisineTypes: ["French", "California"],
                neighborhood: "Berkeley",
                city: "Berkeley",
                coverageStatus: .reviewed,
                sourceType: .newsletter,
                sourceDetail: "Eater SF"
            )
        )
        
        RestaurantRowExample(
            restaurant: Restaurant(
                userId: UUID(),
                name: "State Bird Provisions",
                cuisineTypes: ["American"],
                city: "San Francisco",
                coverageStatus: .wantToVisit,
                sourceType: .instagram,
                sourceDetail: "@sfeats"
            )
        )
        
        RestaurantRowExample(
            restaurant: Restaurant(
                userId: UUID(),
                name: "Tartine Bakery",
                cuisineTypes: ["Bakery"],
                neighborhood: "Mission",
                city: "San Francisco",
                coverageStatus: .visited,
                sourceType: .friend,
                sourceDetail: "Sarah"
            )
        )
    }
}

#Preview("Compact Rows") {
    List {
        ForEach(SourceType.allCases, id: \.self) { sourceType in
            CompactRestaurantRow(
                restaurant: Restaurant(
                    userId: UUID(),
                    name: "Sample Restaurant",
                    city: "San Francisco",
                    sourceType: sourceType
                )
            )
        }
    }
}

#Preview("Detailed Source Rows") {
    ScrollView {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(SourceType.allCases, id: \.self) { sourceType in
                DetailedSourceRow(
                    restaurant: Restaurant(
                        userId: UUID(),
                        name: "Restaurant Name",
                        city: "San Francisco",
                        sourceType: sourceType,
                        sourceDetail: "Example source detail"
                    )
                )
                .padding()
                .background(Color.secondary.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
    }
}
