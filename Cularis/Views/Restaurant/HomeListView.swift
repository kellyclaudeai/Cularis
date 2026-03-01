//
//  HomeListView.swift
//  Cularis
//
//  Home screen showing restaurant list with filter button integration
//  Story 3.2: Full-Text Search - Local SwiftData (debounced search)
//  Story 3.3: Filter Button & Active Count Badge - Integration Example
//  Story 3.4: Filter Sheet integration
//  Story 3.8: Empty States - No Results (EmptySearchResultsView integration)
//

import SwiftUI
import SwiftData

struct HomeListView: View {
    // MARK: - Environment
    
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Restaurant.dateSaved, order: .reverse) private var restaurants: [Restaurant]
    
    // MARK: - State
    
    @State private var filterState = FilterState()
    @State private var showingFilterSheet = false
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var searchTask: Task<Void, Never>?
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            restaurantList
                .navigationTitle("Restaurants")
                .searchable(text: $searchText, prompt: "Search restaurants, cuisine, notes...")
                .onChange(of: searchText) { oldValue, newValue in
                    // Cancel any pending search task
                    searchTask?.cancel()
                    
                    // If search is empty, clear immediately without debounce
                    if newValue.isEmpty {
                        isSearching = false
                        return
                    }
                    
                    // Set loading state
                    isSearching = true
                    
                    // Create debounced search task (300ms delay)
                    searchTask = Task {
                        try? await Task.sleep(for: .milliseconds(300))
                        
                        // Check if task was cancelled
                        if Task.isCancelled {
                            return
                        }
                        
                        // Perform search (filtering happens in filteredRestaurants)
                        // The actual search is done in the computed property
                        // This delay just prevents excessive re-computations
                        
                        // Clear loading state
                        isSearching = false
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        // Export button for all filtered restaurants
                        ExportButton(restaurants: filteredRestaurants)
                            .foregroundStyle(.secondary)
                    }
                    
                    ToolbarItem(placement: .navigationBarTrailing) {
                        // Filter button with active count badge
                        FilterButton(activeCount: filterState.activeFilterCount) {
                            showingFilterSheet = true
                        }
                    }
                    
                    ToolbarItem(placement: .navigationBarTrailing) {
                        // Add restaurant button
                        Button {
                            // TODO: Present add restaurant sheet (Story 3.x)
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 24))
                        }
                    }
                }
                .sheet(isPresented: $showingFilterSheet) {
                    FilterSheet(filterState: $filterState, restaurants: restaurants)
                }
        }
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private var restaurantList: some View {
        if isSearching {
            // Show loading state while search is debouncing
            List {
                ForEach(0..<5, id: \.self) { _ in
                    SkeletonRestaurantRow()
                }
            }
        } else if filteredRestaurants.isEmpty {
            emptyState
        } else {
            List {
                ForEach(filteredRestaurants) { restaurant in
                    NavigationLink {
                        // TODO: Navigate to RestaurantDetailView
                        Text("Detail for \(restaurant.name)")
                    } label: {
                        restaurantRow(restaurant)
                    }
                }
            }
        }
    }
    
    private func restaurantRow(_ restaurant: Restaurant) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            // Name
            Text(restaurant.name)
                .font(.system(size: 17, weight: .semibold))
            
            // Metadata row: cuisine and location
            HStack(spacing: 4) {
                if !restaurant.cuisineTypes.isEmpty {
                    Text(restaurant.cuisineTypes.joined(separator: ", "))
                }
                
                if !restaurant.cuisineTypes.isEmpty {
                    Text("·")
                }
                
                Text("\(restaurant.neighborhood ?? ""), \(restaurant.city)")
            }
            .font(.system(size: 15))
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
    
    @ViewBuilder
    private var emptyState: some View {
        if restaurants.isEmpty {
            // Truly empty - no restaurants at all
            EmptyRestaurantListView {
                // TODO: Present add restaurant sheet (Story 3.x)
            }
        } else {
            // Has restaurants but search/filter returned no results
            EmptySearchResultsView(
                searchQuery: searchText,
                hasActiveFilters: filterState.hasActiveFilters,
                onClearSearch: {
                    searchText = ""
                },
                onClearFilters: {
                    filterState.clearAll()
                }
            )
        }
    }
    
    // MARK: - Computed Properties
    
    /// Restaurants filtered by search text and filter state
    /// Uses comprehensive full-text search across name, cuisine, neighborhood, city, notes, tags, and source
    private var filteredRestaurants: [Restaurant] {
        var results = restaurants
        
        // Apply search filter using RestaurantSearchBar's comprehensive search
        // Searches across: name, cuisine, neighborhood, city, notes, tags, source
        if !searchText.isEmpty {
            results = RestaurantSearchBar.filterRestaurants(results, searchText: searchText)
        }
        
        // Apply filter state
        results = results.filter { filterState.matches($0) }
        
        return results
    }
}

// MARK: - Skeleton Loading View

/// Skeleton placeholder row shown during search debounce
private struct SkeletonRestaurantRow: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Name skeleton
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(height: 20)
                .frame(maxWidth: 200)
            
            // Metadata skeleton
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.2))
                .frame(height: 16)
                .frame(maxWidth: 150)
        }
        .padding(.vertical, 4)
        .opacity(isAnimating ? 0.5 : 1.0)
        .animation(
            .easeInOut(duration: 0.8)
            .repeatForever(autoreverses: true),
            value: isAnimating
        )
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Previews

#Preview("Empty State") {
    HomeListView()
        .modelContainer(for: Restaurant.self, inMemory: true)
}

#Preview("With Restaurants") {
    let container = try! ModelContainer(for: Restaurant.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let context = container.mainContext
    
    // Add sample restaurants
    let userId = UUID()
    let restaurants = [
        Restaurant(
            userId: userId,
            name: "Chez Panisse",
            cuisineTypes: ["French", "California"],
            neighborhood: "Berkeley",
            city: "Berkeley",
            coverageStatus: .reviewed,
            sourceType: .newsletter,
            sourceDetail: "Eater SF",
            tags: ["fine-dining", "date-night"]
        ),
        Restaurant(
            userId: userId,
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
            userId: userId,
            name: "State Bird Provisions",
            cuisineTypes: ["American", "Contemporary"],
            neighborhood: "Fillmore",
            city: "San Francisco",
            coverageStatus: .wantToVisit,
            sourceType: .instagram,
            sourceDetail: "@sfoodie",
            tags: ["dim-sum-style"]
        )
    ]
    
    restaurants.forEach { context.insert($0) }
    
    return HomeListView()
        .modelContainer(container)
}

#Preview("With Active Filters") {
    let container = try! ModelContainer(for: Restaurant.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let context = container.mainContext
    
    let userId = UUID()
    let restaurant = Restaurant(
        userId: userId,
        name: "Test Restaurant",
        cuisineTypes: ["Italian"],
        city: "San Francisco",
        coverageStatus: .visited
    )
    context.insert(restaurant)
    
    let view = HomeListView()
    view.filterState.coverageStatuses.insert(.visited)
    view.filterState.cuisineTypes.insert("Italian")
    view.filterState.cities.insert("San Francisco")
    
    return view
        .modelContainer(container)
}
