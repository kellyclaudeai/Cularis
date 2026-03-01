//
//  SkeletonRestaurantRow.swift
//  Cularis
//
//  SwiftUI skeleton loading component for restaurant list rows
//

import SwiftUI

/// Skeleton placeholder for restaurant row with shimmer animation
///
/// Displays:
/// - Placeholder rectangles matching RestaurantRow layout (name, metadata, status badge)
/// - Animated shimmer effect (gradient sweep)
/// - Surface color + 10% opacity overlay for shimmer
///
/// Usage:
/// ```swift
/// List {
///     ForEach(0..<5) { _ in
///         SkeletonRestaurantRow()
///     }
/// }
/// ```
struct SkeletonRestaurantRow: View {
    
    // MARK: - Animation State
    
    /// Controls shimmer animation phase
    @State private var shimmerPhase: CGFloat = 0
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 12) {
            // Left: Name + metadata column
            VStack(alignment: .leading, spacing: 8) {
                // Restaurant name placeholder (17pt height)
                RoundedRectangle(cornerRadius: 4)
                    .fill(shimmerGradient)
                    .frame(width: 180, height: 20)
                
                // Metadata placeholder (15pt height)
                RoundedRectangle(cornerRadius: 4)
                    .fill(shimmerGradient)
                    .frame(width: 140, height: 16)
            }
            
            Spacer()
            
            // Right: Status badge + source icon
            HStack(spacing: 8) {
                // Status badge placeholder (circular)
                Circle()
                    .fill(shimmerGradient)
                    .frame(width: 24, height: 24)
                
                // Source icon placeholder (circular)
                Circle()
                    .fill(shimmerGradient)
                    .frame(width: 16, height: 16)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .onAppear {
            startShimmerAnimation()
        }
    }
    
    // MARK: - Shimmer Gradient
    
    /// Shimmer gradient: surface color with 10% opacity overlay that sweeps across
    private var shimmerGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(stops: [
                .init(color: surfaceColor.opacity(0.3), location: 0),
                .init(color: surfaceColor.opacity(0.5), location: shimmerPhase - 0.2),
                .init(color: surfaceColor.opacity(0.7), location: shimmerPhase),
                .init(color: surfaceColor.opacity(0.5), location: shimmerPhase + 0.2),
                .init(color: surfaceColor.opacity(0.3), location: 1)
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    // MARK: - Animation
    
    /// Starts repeating shimmer animation
    private func startShimmerAnimation() {
        withAnimation(
            .easeInOut(duration: 1.5)
            .repeatForever(autoreverses: false)
        ) {
            shimmerPhase = 1.0
        }
    }
    
    // MARK: - Design System Colors
    
    /// Surface color (#FFFFFF)
    private var surfaceColor: Color {
        Color(red: 0xFF / 255.0, green: 0xFF / 255.0, blue: 0xFF / 255.0)
    }
    
    /// Text muted color for skeleton base
    private var skeletonBaseColor: Color {
        Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
    }
}

// MARK: - Skeleton Restaurant List

/// Displays 5-8 skeleton rows for loading state
///
/// Usage in List:
/// ```swift
/// if isLoading {
///     SkeletonRestaurantList()
/// }
/// ```
struct SkeletonRestaurantList: View {
    
    /// Number of skeleton rows to display (default: 6)
    let count: Int
    
    init(count: Int = 6) {
        self.count = count
    }
    
    var body: some View {
        ForEach(0..<count, id: \.self) { _ in
            SkeletonRestaurantRow()
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
        }
    }
}

// MARK: - Preview

#Preview("Skeleton Restaurant Row - Single") {
    List {
        SkeletonRestaurantRow()
    }
    .listStyle(.insetGrouped)
}

#Preview("Skeleton Restaurant Row - List (6 rows)") {
    List {
        SkeletonRestaurantList()
    }
    .listStyle(.insetGrouped)
    .background(Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0))
}

#Preview("Skeleton Restaurant Row - List (8 rows)") {
    List {
        SkeletonRestaurantList(count: 8)
    }
    .listStyle(.insetGrouped)
    .background(Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0))
}

#Preview("Skeleton Restaurant Row - Loading State Context") {
    NavigationStack {
        List {
            Section {
                SkeletonRestaurantList()
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Restaurants")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {} label: {
                    Image(systemName: "plus.circle.fill")
                }
                .disabled(true)
            }
        }
    }
}
