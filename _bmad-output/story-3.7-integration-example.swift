//
//  Story 3.7: Sort Options - Integration Example
//  
//  This file shows how to integrate SortMenu into the restaurant list screen
//  DO NOT ADD TO PROJECT - Reference only
//

import SwiftUI
import SwiftData

/// Example: Home screen with integrated sort menu
struct RestaurantListView: View {
    // MARK: - State
    
    @Query private var restaurants: [Restaurant]
    @State private var sortOption: RestaurantSortOption = .dateSavedNewest
    @State private var searchText: String = ""
    
    // MARK: - Computed Properties
    
    /// Restaurants filtered by search and sorted by selected option
    private var displayedRestaurants: [Restaurant] {
        let filtered = searchText.isEmpty 
            ? restaurants 
            : restaurants.filter { 
                $0.name.localizedCaseInsensitiveContains(searchText) 
            }
        
        return sortOption.sort(filtered)
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            List(displayedRestaurants) { restaurant in
                NavigationLink(destination: RestaurantDetailView(restaurant: restaurant)) {
                    RestaurantRow(restaurant: restaurant)
                }
            }
            .navigationTitle("Restaurants")
            .searchable(text: $searchText, prompt: "Search restaurants...")
            .toolbar {
                // Filter button (Story 3.6)
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        // Show filter sheet
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
                
                // Sort button (Story 3.7) ← NEW
                ToolbarItem(placement: .topBarTrailing) {
                    SortMenu(currentSort: $sortOption)
                }
                
                // Add button
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        // Show add restaurant sheet
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .overlay {
                if displayedRestaurants.isEmpty {
                    emptyState
                }
            }
        }
    }
    
    // MARK: - Empty State
    
    @ViewBuilder
    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Restaurants", systemImage: "fork.knife")
        } description: {
            if searchText.isEmpty {
                Text("Tap + to add your first restaurant")
            } else {
                Text("No restaurants match '\(searchText)'")
            }
        }
    }
}

// MARK: - Row Component

/// Simple restaurant row for list display
struct RestaurantRow: View {
    let restaurant: Restaurant
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(restaurant.name)
                    .font(.headline)
                
                Spacer()
                
                coverageStatusBadge
            }
            
            HStack(spacing: 4) {
                if !restaurant.cuisineTypes.isEmpty {
                    Text(restaurant.cuisineTypes.joined(separator: ", "))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                if !restaurant.cuisineTypes.isEmpty {
                    Text("·")
                        .foregroundStyle(.secondary)
                }
                
                Text("\(restaurant.neighborhood ?? ""), \(restaurant.city)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    @ViewBuilder
    private var coverageStatusBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: statusIcon)
                .font(.caption)
            
            Text(restaurant.coverageStatus.displayName)
                .font(.caption)
        }
        .foregroundStyle(statusColor)
    }
    
    private var statusIcon: String {
        switch restaurant.coverageStatus {
        case .wantToVisit: return "bookmark.circle"
        case .visited: return "checkmark.circle.fill"
        case .reviewed: return "pencil.circle.fill"
        case .published: return "newspaper.circle.fill"
        }
    }
    
    private var statusColor: Color {
        switch restaurant.coverageStatus {
        case .wantToVisit: return .secondary
        case .visited: return .green
        case .reviewed: return .blue
        case .published: return .purple
        }
    }
}

// MARK: - Persistence Example

/// Example: Persisting sort preference with AppStorage
struct RestaurantListViewWithPersistence: View {
    @Query private var restaurants: [Restaurant]
    
    // Sort preference persisted across app launches
    @AppStorage("restaurantSortOption") 
    private var sortOptionRawValue: String = RestaurantSortOption.dateSavedNewest.rawValue
    
    private var sortOption: Binding<RestaurantSortOption> {
        Binding(
            get: { 
                RestaurantSortOption(rawValue: sortOptionRawValue) ?? .dateSavedNewest 
            },
            set: { 
                sortOptionRawValue = $0.rawValue 
            }
        )
    }
    
    var body: some View {
        NavigationStack {
            List(sortOption.wrappedValue.sort(restaurants)) { restaurant in
                RestaurantRow(restaurant: restaurant)
            }
            .navigationTitle("Restaurants")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SortMenu(currentSort: sortOption)
                }
            }
        }
    }
}

// MARK: - Filter + Sort Example

/// Example: Combining filters (Story 3.6) and sort (Story 3.7)
struct RestaurantListViewWithFilterAndSort: View {
    @Query private var restaurants: [Restaurant]
    @State private var sortOption: RestaurantSortOption = .dateSavedNewest
    @State private var filterCoverageStatus: Set<CoverageStatus> = Set(CoverageStatus.allCases)
    @State private var filterCuisines: Set<String> = []
    
    private var displayedRestaurants: [Restaurant] {
        // Step 1: Filter by coverage status
        let statusFiltered = restaurants.filter { restaurant in
            filterCoverageStatus.contains(restaurant.coverageStatus)
        }
        
        // Step 2: Filter by cuisine (if any selected)
        let cuisineFiltered = filterCuisines.isEmpty 
            ? statusFiltered
            : statusFiltered.filter { restaurant in
                !Set(restaurant.cuisineTypes).isDisjoint(with: filterCuisines)
            }
        
        // Step 3: Sort
        return sortOption.sort(cuisineFiltered)
    }
    
    var body: some View {
        NavigationStack {
            List(displayedRestaurants) { restaurant in
                RestaurantRow(restaurant: restaurant)
            }
            .navigationTitle("Restaurants")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    // Filter button
                    Button {
                        // Show filter sheet
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                            if filterCoverageStatus.count < CoverageStatus.allCases.count || !filterCuisines.isEmpty {
                                Text("\(activeFilterCount)")
                                    .font(.caption)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.blue, in: Capsule())
                            }
                        }
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    SortMenu(currentSort: $sortOption)
                }
            }
        }
    }
    
    private var activeFilterCount: Int {
        var count = 0
        if filterCoverageStatus.count < CoverageStatus.allCases.count {
            count += 1
        }
        if !filterCuisines.isEmpty {
            count += 1
        }
        return count
    }
}

// MARK: - Preview

#Preview("Restaurant List with Sort") {
    RestaurantListView()
        .modelContainer(for: Restaurant.self, inMemory: true)
}

#Preview("With Persistence") {
    RestaurantListViewWithPersistence()
        .modelContainer(for: Restaurant.self, inMemory: true)
}

#Preview("With Filter + Sort") {
    RestaurantListViewWithFilterAndSort()
        .modelContainer(for: Restaurant.self, inMemory: true)
}
