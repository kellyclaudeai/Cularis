//
//  EmptyRestaurantListView.swift
//  Cularis
//
//  Empty state view for when the user has no restaurants saved yet
//  Story 10.3: Empty States - Zero Restaurants
//

import SwiftUI

/// Empty state view displayed when restaurant list is empty
///
/// Features:
/// - Large SF Symbol icon (book.closed or list.bullet.rectangle)
/// - Headline: "No Restaurants Yet"
/// - Body text: "Tap + to add your first restaurant"
/// - Optional "Add Restaurant" button (shortcut action)
/// - Editorial Warmth palette styling
/// - Fade-in animation (0.4s)
///
/// Usage:
/// ```swift
/// if restaurants.isEmpty {
///     EmptyRestaurantListView {
///         // Present Add Restaurant sheet
///         showingAddRestaurant = true
///     }
/// }
/// ```
///
/// Designed per UX spec § 5 (Home Screen Empty State)
struct EmptyRestaurantListView: View {
    
    // MARK: - Properties
    
    /// Action to perform when Add Restaurant button is tapped
    var onAddRestaurant: () -> Void
    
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
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: Design.spacing) {
            Spacer()
            
            // Icon (48pt, book.closed SF Symbol)
            Image(systemName: "book.closed")
                .font(.system(size: Design.iconSize))
                .foregroundStyle(.secondary)
                .symbolRenderingMode(.hierarchical)
            
            // Headline: "No Restaurants Yet"
            Text("No Restaurants Yet")
                .font(Design.headlineFont)
                .foregroundStyle(.primary)
            
            // Body text: "Tap + to add your first restaurant"
            Text("Tap + to add your first restaurant")
                .font(Design.bodyFont)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: Design.contentMaxWidth)
            
            // Optional "Add Restaurant" button (shortcut)
            Button {
                onAddRestaurant()
            } label: {
                Text("Add Restaurant")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: Design.buttonHeight)
                    .background(Color("Primary", bundle: nil))
                    .cornerRadius(Design.buttonCornerRadius)
            }
            .frame(maxWidth: Design.contentMaxWidth)
            .padding(.top, 8)
            
            Spacer()
        }
        .padding(.horizontal, 24)
        .opacity(isVisible ? 1 : 0)
        .animation(.easeOut(duration: Design.fadeInDuration), value: isVisible)
        .onAppear {
            isVisible = true
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("No restaurants saved yet. Tap the plus button to add your first restaurant, or use the Add Restaurant button below.")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Preview

#Preview("Empty State") {
    NavigationStack {
        EmptyRestaurantListView {
            print("Add Restaurant tapped")
        }
        .navigationTitle("Restaurants")
    }
}

#Preview("Empty State - Dark Mode") {
    NavigationStack {
        EmptyRestaurantListView {
            print("Add Restaurant tapped")
        }
        .navigationTitle("Restaurants")
    }
    .preferredColorScheme(.dark)
}

#Preview("Empty State - Large Text") {
    NavigationStack {
        EmptyRestaurantListView {
            print("Add Restaurant tapped")
        }
        .navigationTitle("Restaurants")
    }
    .environment(\.sizeCategory, .accessibilityExtraExtraLarge)
}
