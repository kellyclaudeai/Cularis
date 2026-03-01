//
//  EmptySearchResultsView.swift
//  Cularis
//
//  Empty state view for when search/filter returns no results
//  Story 3.8: Empty States - No Results
//

import SwiftUI

/// Empty state view displayed when search/filter returns no matching restaurants
///
/// Features:
/// - SF Symbol magnifyingglass icon
/// - Headline: "No Restaurants Found"
/// - Context-adaptive body text (search query, active filters, or both)
/// - Context-dependent action buttons (Clear Search, Clear Filters, or both)
/// - Editorial Warmth palette styling
/// - Fade-in animation (0.4s)
///
/// Context Logic:
/// - **Search only:** "No restaurants match '\(query)'" + "Clear Search" button
/// - **Filters only:** "No restaurants match your filters" + "Clear Filters" button
/// - **Both:** "No restaurants match '\(query)' with current filters" + both buttons
///
/// Usage:
/// ```swift
/// if filteredRestaurants.isEmpty && (hasSearch || hasFilters) {
///     EmptySearchResultsView(
///         searchQuery: searchText,
///         hasActiveFilters: filterState.hasActiveFilters,
///         onClearSearch: { searchText = "" },
///         onClearFilters: { filterState.clearAll() }
///     )
/// }
/// ```
///
/// Designed per UX spec § 5 (Home Screen Empty State - No Results)
struct EmptySearchResultsView: View {
    
    // MARK: - Properties
    
    /// Current search query (empty string if no search)
    let searchQuery: String
    
    /// Whether filters are currently active
    let hasActiveFilters: Bool
    
    /// Action to clear search text
    var onClearSearch: () -> Void
    
    /// Action to clear all filters
    var onClearFilters: () -> Void
    
    // MARK: - Animation State
    
    @State private var isVisible: Bool = false
    
    // MARK: - Constants
    
    private enum Design {
        static let iconSize: CGFloat = 48
        static let headlineFont: Font = .system(size: 20, weight: .semibold)
        static let bodyFont: Font = .system(size: 15, weight: .regular)
        static let buttonHeight: CGFloat = 50
        static let buttonCornerRadius: CGFloat = 12
        static let contentMaxWidth: CGFloat = 280
        static let spacing: CGFloat = 16
        static let fadeInDuration: CGFloat = 0.4
    }
    
    // MARK: - Computed Properties
    
    /// Whether search is active (non-empty query)
    private var hasSearch: Bool {
        !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    /// Context-adaptive body text based on search and filter state
    private var bodyText: String {
        if hasSearch && hasActiveFilters {
            // Both search and filters active
            return "No restaurants match '\(searchQuery)' with current filters"
        } else if hasSearch {
            // Search only
            return "No restaurants match '\(searchQuery)'"
        } else if hasActiveFilters {
            // Filters only
            return "No restaurants match your filters"
        } else {
            // Neither (fallback - should not normally appear in this state)
            return "No restaurants found"
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: Design.spacing) {
            Spacer()
            
            // Icon (48pt, magnifyingglass SF Symbol)
            Image(systemName: "magnifyingglass")
                .font(.system(size: Design.iconSize))
                .foregroundStyle(.secondary)
                .symbolRenderingMode(.hierarchical)
            
            // Headline: "No Restaurants Found"
            Text("No Restaurants Found")
                .font(Design.headlineFont)
                .foregroundStyle(.primary)
            
            // Body text: context-adaptive message
            Text(bodyText)
                .font(Design.bodyFont)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: Design.contentMaxWidth)
            
            // Action buttons (context-dependent)
            actionButtons
            
            Spacer()
        }
        .padding(.horizontal, 24)
        .opacity(isVisible ? 1 : 0)
        .animation(.easeOut(duration: Design.fadeInDuration), value: isVisible)
        .onAppear {
            isVisible = true
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabelText)
    }
    
    // MARK: - Subviews
    
    /// Context-dependent action buttons
    @ViewBuilder
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Clear Search button (if search is active)
            if hasSearch {
                Button {
                    onClearSearch()
                    // Haptic feedback
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                } label: {
                    Text("Clear Search")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: Design.buttonHeight)
                        .background(Color("Primary", bundle: nil))
                        .cornerRadius(Design.buttonCornerRadius)
                }
                .frame(maxWidth: Design.contentMaxWidth)
                .accessibilityLabel("Clear search for '\(searchQuery)'")
                .accessibilityHint("Removes the search filter")
            }
            
            // Clear Filters button (if filters are active)
            if hasActiveFilters {
                Button {
                    onClearFilters()
                    // Haptic feedback
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                } label: {
                    Text("Clear Filters")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(hasSearch ? Color("Primary", bundle: nil) : .white)
                        .frame(maxWidth: .infinity)
                        .frame(height: Design.buttonHeight)
                        .background(hasSearch ? Color.clear : Color("Primary", bundle: nil))
                        .overlay(
                            RoundedRectangle(cornerRadius: Design.buttonCornerRadius)
                                .stroke(Color("Primary", bundle: nil), lineWidth: hasSearch ? 2 : 0)
                        )
                        .cornerRadius(Design.buttonCornerRadius)
                }
                .frame(maxWidth: Design.contentMaxWidth)
                .accessibilityLabel("Clear all filters")
                .accessibilityHint("Removes all active filters")
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Accessibility
    
    /// Accessibility label combining all content
    private var accessibilityLabelText: String {
        var label = "No restaurants found. \(bodyText). "
        
        if hasSearch && hasActiveFilters {
            label += "Tap Clear Search to remove the search filter, or Clear Filters to remove all filters."
        } else if hasSearch {
            label += "Tap Clear Search to remove the search filter."
        } else if hasActiveFilters {
            label += "Tap Clear Filters to remove all filters."
        }
        
        return label
    }
}

// MARK: - Preview

#Preview("Search Only") {
    NavigationStack {
        EmptySearchResultsView(
            searchQuery: "sushi",
            hasActiveFilters: false,
            onClearSearch: { print("Clear search") },
            onClearFilters: { print("Clear filters") }
        )
        .navigationTitle("Restaurants")
    }
}

#Preview("Filters Only") {
    NavigationStack {
        EmptySearchResultsView(
            searchQuery: "",
            hasActiveFilters: true,
            onClearSearch: { print("Clear search") },
            onClearFilters: { print("Clear filters") }
        )
        .navigationTitle("Restaurants")
    }
}

#Preview("Both Search and Filters") {
    NavigationStack {
        EmptySearchResultsView(
            searchQuery: "ramen",
            hasActiveFilters: true,
            onClearSearch: { print("Clear search") },
            onClearFilters: { print("Clear filters") }
        )
        .navigationTitle("Restaurants")
    }
}

#Preview("Dark Mode - Search Only") {
    NavigationStack {
        EmptySearchResultsView(
            searchQuery: "pizza",
            hasActiveFilters: false,
            onClearSearch: { print("Clear search") },
            onClearFilters: { print("Clear filters") }
        )
        .navigationTitle("Restaurants")
    }
    .preferredColorScheme(.dark)
}

#Preview("Large Text - Both") {
    NavigationStack {
        EmptySearchResultsView(
            searchQuery: "italian",
            hasActiveFilters: true,
            onClearSearch: { print("Clear search") },
            onClearFilters: { print("Clear filters") }
        )
        .navigationTitle("Restaurants")
    }
    .environment(\.sizeCategory, .accessibilityExtraExtraLarge)
}

#Preview("Long Search Query") {
    NavigationStack {
        EmptySearchResultsView(
            searchQuery: "farm-to-table sustainable organic restaurants",
            hasActiveFilters: false,
            onClearSearch: { print("Clear search") },
            onClearFilters: { print("Clear filters") }
        )
        .navigationTitle("Restaurants")
    }
}
