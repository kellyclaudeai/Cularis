//
//  FilterSheet.swift
//  Cularis
//
//  Filter sheet UI with coverage status filter
//  Story 3.4: Filter Sheet - UI & Coverage Status Filter
//
//  Design Specs (from ux-design.md § 7):
//  - Sheet presentation: medium detent (half-screen), drag to dismiss
//  - Title: "Filters" with close button
//  - Coverage Status section: 4 checkboxes (want-to-visit, visited, reviewed, published)
//  - Multi-select: can select multiple coverage statuses
//  - "Clear All" button (top-right, clears all filters)
//  - "Apply" button (bottom, dismisses sheet)
//  - Checkmark style: checkmark.circle.fill (checked), circle (unchecked)
//

import SwiftUI

/// Filter sheet for selecting coverage status and other filters
struct FilterSheet: View {
    // MARK: - Properties
    
    /// Binding to FilterState for two-way filter updates
    @Binding var filterState: FilterState
    
    /// Available restaurants for populating dynamic filter options
    var restaurants: [Restaurant]
    
    /// Environment dismiss action to close sheet
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Constants
    
    private let wineRed = Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
    private let mutedText = Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
    
    // MARK: - Computed Properties
    
    /// Available cuisine types from all restaurants (sorted alphabetically)
    private var availableCuisines: [String] {
        let allCuisines = restaurants.flatMap { $0.cuisineTypes }
        return Array(Set(allCuisines)).sorted()
    }
    
    /// Available cities from all restaurants (sorted alphabetically)
    private var availableCities: [String] {
        let allCities = restaurants.map { $0.city }
        return Array(Set(allCities)).sorted()
    }
    
    /// Available tags from all restaurants (sorted alphabetically)
    private var availableTags: [String] {
        let allTags = restaurants.flatMap { $0.tags }
        return Array(Set(allTags)).sorted()
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Coverage Status Section
                    coverageStatusSection
                    
                    Divider()
                    
                    // Cuisine Type Section
                    cuisineSection
                    
                    Divider()
                    
                    // City Section
                    citySection
                    
                    Divider()
                    
                    // Source Type Section
                    sourceTypeSection
                    
                    Divider()
                    
                    // Tags Section
                    tagsSection
                }
                .padding()
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    closeButton
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    clearAllButton
                }
            }
            .safeAreaInset(edge: .bottom) {
                applyButton
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Subviews
    
    /// Coverage Status filter section
    @ViewBuilder
    private var coverageStatusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Coverage Status")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
            
            VStack(spacing: 12) {
                ForEach(CoverageStatus.allCases, id: \.self) { status in
                    coverageStatusCheckbox(for: status)
                }
            }
        }
    }
    
    /// Cuisine filter section
    @ViewBuilder
    private var cuisineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cuisine")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
            
            if availableCuisines.isEmpty {
                Text("No cuisines available")
                    .font(.system(size: 15))
                    .foregroundStyle(mutedText)
            } else {
                VStack(spacing: 12) {
                    ForEach(availableCuisines, id: \.self) { cuisine in
                        filterCheckbox(
                            title: cuisine,
                            isSelected: filterState.cuisineTypes.contains(cuisine),
                            toggle: { toggleCuisine(cuisine) }
                        )
                    }
                }
            }
        }
    }
    
    /// City filter section
    @ViewBuilder
    private var citySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("City")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
            
            if availableCities.isEmpty {
                Text("No cities available")
                    .font(.system(size: 15))
                    .foregroundStyle(mutedText)
            } else {
                VStack(spacing: 12) {
                    ForEach(availableCities, id: \.self) { city in
                        filterCheckbox(
                            title: city,
                            isSelected: filterState.cities.contains(city),
                            toggle: { toggleCity(city) }
                        )
                    }
                }
            }
        }
    }
    
    /// Source Type filter section
    @ViewBuilder
    private var sourceTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Source Type")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
            
            VStack(spacing: 12) {
                ForEach(SourceType.allCases, id: \.self) { sourceType in
                    sourceTypeCheckbox(for: sourceType)
                }
            }
        }
    }
    
    /// Tags filter section
    @ViewBuilder
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tags")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
            
            if availableTags.isEmpty {
                Text("No tags available")
                    .font(.system(size: 15))
                    .foregroundStyle(mutedText)
            } else {
                VStack(spacing: 12) {
                    ForEach(availableTags, id: \.self) { tag in
                        filterCheckbox(
                            title: tag,
                            isSelected: filterState.tags.contains(tag),
                            toggle: { toggleTag(tag) }
                        )
                    }
                }
            }
        }
    }
    
    /// Individual coverage status checkbox
    @ViewBuilder
    private func coverageStatusCheckbox(for status: CoverageStatus) -> some View {
        Button {
            toggleCoverageStatus(status)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected(status) ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected(status) ? wineRed : mutedText)
                
                Text(status.displayName)
                    .font(.system(size: 17))
                    .foregroundStyle(.primary)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(status.displayName), \(isSelected(status) ? "selected" : "not selected")")
        .accessibilityHint("Double tap to toggle selection")
        .accessibilityAddTraits(isSelected(status) ? .isSelected : [])
    }
    
    /// Generic filter checkbox (for cuisine, city, tags)
    @ViewBuilder
    private func filterCheckbox(title: String, isSelected: Bool, toggle: @escaping () -> Void) -> some View {
        Button {
            toggle()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? wineRed : mutedText)
                
                Text(title)
                    .font(.system(size: 17))
                    .foregroundStyle(.primary)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(isSelected ? "selected" : "not selected")")
        .accessibilityHint("Double tap to toggle selection")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    /// Individual source type checkbox (with icon)
    @ViewBuilder
    private func sourceTypeCheckbox(for sourceType: SourceType) -> some View {
        Button {
            toggleSourceType(sourceType)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isSourceTypeSelected(sourceType) ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSourceTypeSelected(sourceType) ? wineRed : mutedText)
                
                Image(systemName: sourceType.iconName)
                    .font(.system(size: 16))
                    .foregroundStyle(mutedText)
                    .frame(width: 24)
                
                Text(sourceType.displayName)
                    .font(.system(size: 17))
                    .foregroundStyle(.primary)
                
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(sourceType.displayName), \(isSourceTypeSelected(sourceType) ? "selected" : "not selected")")
        .accessibilityHint("Double tap to toggle selection")
        .accessibilityAddTraits(isSourceTypeSelected(sourceType) ? .isSelected : [])
    }
    
    /// Close button (X icon)
    @ViewBuilder
    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .accessibilityLabel("Close")
    }
    
    /// Clear All button
    @ViewBuilder
    private var clearAllButton: some View {
        Button {
            clearAllFilters()
        } label: {
            Text("Clear All")
                .font(.system(size: 15))
                .foregroundStyle(filterState.hasActiveFilters ? wineRed : mutedText)
        }
        .disabled(!filterState.hasActiveFilters)
        .accessibilityLabel("Clear all filters")
        .accessibilityHint(filterState.hasActiveFilters ? "Removes all active filters" : "No filters to clear")
    }
    
    /// Apply button (bottom sheet)
    @ViewBuilder
    private var applyButton: some View {
        Button {
            applyFilters()
        } label: {
            Text("Apply Filters")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(wineRed)
                .cornerRadius(12)
        }
        .padding()
        .background(.ultraThinMaterial)
        .accessibilityLabel("Apply filters and close")
    }
    
    // MARK: - Filter Logic
    
    /// Check if a coverage status is currently selected
    private func isSelected(_ status: CoverageStatus) -> Bool {
        filterState.coverageStatuses.contains(status)
    }
    
    /// Toggle coverage status selection
    private func toggleCoverageStatus(_ status: CoverageStatus) {
        if filterState.coverageStatuses.contains(status) {
            filterState.coverageStatuses.remove(status)
        } else {
            filterState.coverageStatuses.insert(status)
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Toggle cuisine selection
    private func toggleCuisine(_ cuisine: String) {
        if filterState.cuisineTypes.contains(cuisine) {
            filterState.cuisineTypes.remove(cuisine)
        } else {
            filterState.cuisineTypes.insert(cuisine)
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Toggle city selection
    private func toggleCity(_ city: String) {
        if filterState.cities.contains(city) {
            filterState.cities.remove(city)
        } else {
            filterState.cities.insert(city)
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Check if a source type is currently selected
    private func isSourceTypeSelected(_ sourceType: SourceType) -> Bool {
        filterState.sourceTypes.contains(sourceType)
    }
    
    /// Toggle source type selection
    private func toggleSourceType(_ sourceType: SourceType) {
        if filterState.sourceTypes.contains(sourceType) {
            filterState.sourceTypes.remove(sourceType)
        } else {
            filterState.sourceTypes.insert(sourceType)
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Toggle tag selection
    private func toggleTag(_ tag: String) {
        if filterState.tags.contains(tag) {
            filterState.tags.remove(tag)
        } else {
            filterState.tags.insert(tag)
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Clear all filters
    private func clearAllFilters() {
        filterState.clearAll()
        
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    /// Apply filters and dismiss sheet
    private func applyFilters() {
        dismiss()
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}

// MARK: - Previews

#Preview("No Filters Active") {
    @Previewable @State var filterState = FilterState()
    
    let sampleRestaurants = [
        Restaurant(
            userId: UUID(),
            name: "Osteria Francescana",
            cuisineTypes: ["Italian", "Fine Dining"],
            city: "Modena",
            coverageStatus: .reviewed,
            sourceType: .friend,
            tags: ["Michelin", "Tasting Menu"]
        ),
        Restaurant(
            userId: UUID(),
            name: "Noma",
            cuisineTypes: ["Nordic", "Fine Dining"],
            city: "Copenhagen",
            coverageStatus: .published,
            sourceType: .instagram,
            tags: ["Michelin", "Seasonal"]
        ),
        Restaurant(
            userId: UUID(),
            name: "Franklin Barbecue",
            cuisineTypes: ["BBQ", "American"],
            city: "Austin",
            coverageStatus: .wantToVisit,
            sourceType: .newsletter,
            tags: ["Casual", "Local Favorite"]
        )
    ]
    
    Text("Tap to open filter sheet")
        .sheet(isPresented: .constant(true)) {
            FilterSheet(filterState: $filterState, restaurants: sampleRestaurants)
        }
}

#Preview("Some Filters Active") {
    @Previewable @State var filterState = FilterState()
    
    let sampleRestaurants = [
        Restaurant(
            userId: UUID(),
            name: "Osteria Francescana",
            cuisineTypes: ["Italian", "Fine Dining"],
            city: "Modena",
            coverageStatus: .reviewed,
            sourceType: .friend,
            tags: ["Michelin", "Tasting Menu"]
        ),
        Restaurant(
            userId: UUID(),
            name: "Noma",
            cuisineTypes: ["Nordic", "Fine Dining"],
            city: "Copenhagen",
            coverageStatus: .published,
            sourceType: .instagram,
            tags: ["Michelin", "Seasonal"]
        )
    ]
    
    Text("Tap to open filter sheet")
        .onAppear {
            filterState.coverageStatuses = [.visited, .reviewed]
            filterState.cuisineTypes = ["Italian"]
            filterState.sourceTypes = [.friend, .instagram]
        }
        .sheet(isPresented: .constant(true)) {
            FilterSheet(filterState: $filterState, restaurants: sampleRestaurants)
        }
}

#Preview("All Filters Populated") {
    @Previewable @State var filterState = FilterState()
    
    let sampleRestaurants = [
        Restaurant(
            userId: UUID(),
            name: "Osteria Francescana",
            cuisineTypes: ["Italian", "Fine Dining"],
            city: "Modena",
            coverageStatus: .reviewed,
            sourceType: .friend,
            tags: ["Michelin", "Tasting Menu"]
        ),
        Restaurant(
            userId: UUID(),
            name: "Noma",
            cuisineTypes: ["Nordic", "Fine Dining"],
            city: "Copenhagen",
            coverageStatus: .published,
            sourceType: .instagram,
            tags: ["Michelin", "Seasonal"]
        ),
        Restaurant(
            userId: UUID(),
            name: "Franklin Barbecue",
            cuisineTypes: ["BBQ", "American"],
            city: "Austin",
            coverageStatus: .wantToVisit,
            sourceType: .newsletter,
            tags: ["Casual", "Local Favorite"]
        ),
        Restaurant(
            userId: UUID(),
            name: "Uchi",
            cuisineTypes: ["Japanese", "Sushi"],
            city: "Austin",
            coverageStatus: .visited,
            sourceType: .tiktok,
            tags: ["Sushi", "Contemporary"]
        ),
        Restaurant(
            userId: UUID(),
            name: "Le Bernardin",
            cuisineTypes: ["French", "Seafood"],
            city: "New York",
            coverageStatus: .published,
            sourceType: .pressTrip,
            tags: ["Michelin", "Seafood"]
        )
    ]
    
    Text("Tap to open filter sheet")
        .onAppear {
            filterState.coverageStatuses = Set(CoverageStatus.allCases)
            filterState.cuisineTypes = ["Italian", "Nordic"]
            filterState.cities = ["Modena", "Austin"]
            filterState.sourceTypes = Set(SourceType.allCases)
            filterState.tags = ["Michelin"]
        }
        .sheet(isPresented: .constant(true)) {
            FilterSheet(filterState: $filterState, restaurants: sampleRestaurants)
        }
}

#Preview("Interactive Demo") {
    struct FilterSheetDemo: View {
        @State private var showSheet = false
        @State private var filterState = FilterState()
        
        let sampleRestaurants = [
            Restaurant(
                userId: UUID(),
                name: "Osteria Francescana",
                cuisineTypes: ["Italian", "Fine Dining"],
                city: "Modena",
                coverageStatus: .reviewed,
                sourceType: .friend,
                tags: ["Michelin", "Tasting Menu"]
            ),
            Restaurant(
                userId: UUID(),
                name: "Noma",
                cuisineTypes: ["Nordic", "Fine Dining"],
                city: "Copenhagen",
                coverageStatus: .published,
                sourceType: .instagram,
                tags: ["Michelin", "Seasonal"]
            ),
            Restaurant(
                userId: UUID(),
                name: "Franklin Barbecue",
                cuisineTypes: ["BBQ", "American"],
                city: "Austin",
                coverageStatus: .wantToVisit,
                sourceType: .newsletter,
                tags: ["Casual", "Local Favorite"]
            )
        ]
        
        var body: some View {
            NavigationStack {
                VStack(spacing: 20) {
                    Text("Active Filters: \(filterState.activeFilterCount)")
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        if !filterState.coverageStatuses.isEmpty {
                            Text("Coverage: \(filterState.coverageStatuses.count)")
                                .foregroundStyle(.secondary)
                        }
                        if !filterState.cuisineTypes.isEmpty {
                            Text("Cuisines: \(filterState.cuisineTypes.count)")
                                .foregroundStyle(.secondary)
                        }
                        if !filterState.cities.isEmpty {
                            Text("Cities: \(filterState.cities.count)")
                                .foregroundStyle(.secondary)
                        }
                        if !filterState.sourceTypes.isEmpty {
                            Text("Sources: \(filterState.sourceTypes.count)")
                                .foregroundStyle(.secondary)
                        }
                        if !filterState.tags.isEmpty {
                            Text("Tags: \(filterState.tags.count)")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                    
                    Button("Open Filter Sheet") {
                        showSheet = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .navigationTitle("Filter Demo")
                .sheet(isPresented: $showSheet) {
                    FilterSheet(filterState: $filterState, restaurants: sampleRestaurants)
                }
            }
        }
    }
    
    return FilterSheetDemo()
}
