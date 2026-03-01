//
//  SortMenu.swift
//  Cularis
//
//  Sort menu component for restaurant list toolbar
//  UX Design: § 5 Home Screen (Restaurant List) - Toolbar
//

import SwiftUI

/// Sort menu button with dropdown options
///
/// Displays current sort option and opens menu with all sort options.
/// Selected option is indicated with a checkmark.
///
/// Usage:
/// ```swift
/// SortMenu(currentSort: $sortOption)
/// ```
struct SortMenu: View {
    /// Currently selected sort option (binding)
    @Binding var currentSort: RestaurantSortOption
    
    /// Haptic feedback generator for selection changes
    @State private var selectionFeedback = UISelectionFeedbackGenerator()
    
    var body: some View {
        Menu {
            // Date Saved section
            Section("Date Saved") {
                ForEach([RestaurantSortOption.dateSavedNewest, .dateSavedOldest]) { option in
                    sortButton(for: option)
                }
            }
            
            // Name section
            Section("Name") {
                ForEach([RestaurantSortOption.nameAscending, .nameDescending]) { option in
                    sortButton(for: option)
                }
            }
            
            // Coverage Status section
            Section("Coverage") {
                sortButton(for: .coverageStatus)
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 15, weight: .regular))
                
                Text(currentSort.shortLabel)
                    .font(.system(size: 15, weight: .regular))
            }
            .foregroundStyle(.primary)
        }
    }
    
    /// Creates a menu button for a sort option with checkmark if selected
    @ViewBuilder
    private func sortButton(for option: RestaurantSortOption) -> some View {
        Button {
            withAnimation(.spring(duration: 0.15)) {
                currentSort = option
            }
            
            // Selection haptic feedback
            selectionFeedback.selectionChanged()
        } label: {
            HStack {
                Text(option.displayName)
                
                if currentSort == option {
                    Spacer()
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.blue)
                }
            }
        }
    }
}

// MARK: - Previews

#Preview("Sort Menu - Default (Newest)") {
    NavigationStack {
        List {
            Text("Restaurant 1")
            Text("Restaurant 2")
            Text("Restaurant 3")
        }
        .navigationTitle("Restaurants")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SortMenu(currentSort: .constant(.dateSavedNewest))
            }
        }
    }
}

#Preview("Sort Menu - Name (A-Z)") {
    NavigationStack {
        List {
            Text("Restaurant 1")
            Text("Restaurant 2")
            Text("Restaurant 3")
        }
        .navigationTitle("Restaurants")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SortMenu(currentSort: .constant(.nameAscending))
            }
        }
    }
}

#Preview("Sort Menu - Coverage Status") {
    NavigationStack {
        List {
            Text("Restaurant 1")
            Text("Restaurant 2")
            Text("Restaurant 3")
        }
        .navigationTitle("Restaurants")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SortMenu(currentSort: .constant(.coverageStatus))
            }
        }
    }
}

#Preview("Sort Menu - Interactive Demo") {
    struct InteractiveSortDemo: View {
        @State private var sortOption: RestaurantSortOption = .dateSavedNewest
        
        var body: some View {
            NavigationStack {
                VStack(spacing: 20) {
                    Text("Current Sort:")
                        .font(.headline)
                    
                    Text(sortOption.displayName)
                        .font(.title2)
                        .foregroundStyle(.blue)
                    
                    Divider()
                    
                    Text("Tap the sort button in the toolbar to change sort options")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Spacer()
                }
                .padding()
                .navigationTitle("Sort Demo")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        SortMenu(currentSort: $sortOption)
                    }
                }
            }
        }
    }
    
    return InteractiveSortDemo()
}
