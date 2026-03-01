//
//  FilterButton.swift
//  Cularis
//
//  Filter button with active count badge for restaurant list toolbar
//  Story 3.3: Filter Button & Active Count Badge
//
//  Design Specs:
//  - SF Symbol: line.3.horizontal.decrease.circle
//  - Badge: wine-red background (#8B2635), white text, 16pt circle
//  - Badge position: top-right of icon
//  - Badge appears only when count > 0
//

import SwiftUI

/// Filter button with active filter count badge for toolbar
struct FilterButton: View {
    // MARK: - Properties
    
    /// Number of active filters to display in badge (0 = no badge shown)
    let activeCount: Int
    
    /// Action to execute when button is tapped
    let action: () -> Void
    
    // MARK: - Constants
    
    private let iconSize: CGFloat = 24
    private let badgeSize: CGFloat = 16
    private let badgeFontSize: CGFloat = 10
    private let wineRed = Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
    
    // MARK: - Body
    
    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                // Filter icon
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .font(.system(size: iconSize))
                    .foregroundStyle(.primary)
                
                // Badge (only shown when activeCount > 0)
                if activeCount > 0 {
                    badgeView
                        .offset(x: 4, y: -4)
                }
            }
        }
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Opens filter options")
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private var badgeView: some View {
        ZStack {
            Circle()
                .fill(wineRed)
                .frame(width: badgeSize, height: badgeSize)
            
            Text("\(activeCount)")
                .font(.system(size: badgeFontSize, weight: .bold))
                .foregroundStyle(.white)
                .minimumScaleFactor(0.5) // Scale down for double-digit numbers
        }
        .accessibilityHidden(true) // Badge count included in button label
    }
    
    // MARK: - Accessibility
    
    private var accessibilityLabel: String {
        if activeCount > 0 {
            return "Filter, \(activeCount) active filter\(activeCount == 1 ? "" : "s")"
        } else {
            return "Filter"
        }
    }
}

// MARK: - Previews

#Preview("No Active Filters") {
    NavigationStack {
        VStack {
            Text("Restaurant List")
                .font(.largeTitle)
                .padding()
            
            Spacer()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                FilterButton(activeCount: 0) {
                    print("Filter tapped")
                }
            }
        }
    }
}

#Preview("One Active Filter") {
    NavigationStack {
        VStack {
            Text("Restaurant List")
                .font(.largeTitle)
                .padding()
            
            Spacer()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                FilterButton(activeCount: 1) {
                    print("Filter tapped")
                }
            }
        }
    }
}

#Preview("Multiple Active Filters") {
    NavigationStack {
        VStack {
            Text("Restaurant List")
                .font(.largeTitle)
                .padding()
            
            Spacer()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                FilterButton(activeCount: 5) {
                    print("Filter tapped")
                }
            }
        }
    }
}

#Preview("All States") {
    VStack(spacing: 40) {
        HStack(spacing: 40) {
            VStack {
                FilterButton(activeCount: 0) { }
                Text("No filters")
                    .font(.caption)
            }
            
            VStack {
                FilterButton(activeCount: 1) { }
                Text("1 filter")
                    .font(.caption)
            }
            
            VStack {
                FilterButton(activeCount: 3) { }
                Text("3 filters")
                    .font(.caption)
            }
        }
        
        HStack(spacing: 40) {
            VStack {
                FilterButton(activeCount: 5) { }
                Text("5 filters")
                    .font(.caption)
            }
            
            VStack {
                FilterButton(activeCount: 10) { }
                Text("10 filters")
                    .font(.caption)
            }
            
            VStack {
                FilterButton(activeCount: 99) { }
                Text("99+ filters")
                    .font(.caption)
            }
        }
    }
    .padding()
}
