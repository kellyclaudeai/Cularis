//
//  SourceIconView.swift
//  Cularis
//
//  SwiftUI component for displaying source type icons with consistent styling
//

import SwiftUI

/// Displays a source type icon with accent color styling
///
/// Provides:
/// - SF Symbol icon for each SourceType
/// - Consistent accent color styling (#8B2635 wine-red)
/// - Configurable size
struct SourceIconView: View {
    
    // MARK: - Properties
    
    /// Source type to display
    let sourceType: SourceType
    
    /// Icon size (default: 16)
    let size: CGFloat
    
    // MARK: - Initialization
    
    /// Initialize source icon view
    /// - Parameters:
    ///   - sourceType: The source type to display
    ///   - size: Icon size in points (default: 16)
    init(sourceType: SourceType, size: CGFloat = 16) {
        self.sourceType = sourceType
        self.size = size
    }
    
    // MARK: - Body
    
    var body: some View {
        Image(systemName: sourceType.iconName)
            .font(.system(size: size, weight: .medium))
            .foregroundStyle(accentColor)
    }
    
    // MARK: - Styling
    
    /// Accent color from design-assets.json (wine-red)
    private var accentColor: Color {
        Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
    }
}

// MARK: - Preview

#Preview("Source Icons - All Types") {
    VStack(alignment: .leading, spacing: 16) {
        Text("Source Type Icons")
            .font(.headline)
        
        ForEach(SourceType.allCases, id: \.self) { sourceType in
            HStack(spacing: 12) {
                SourceIconView(sourceType: sourceType)
                Text(sourceType.displayName)
                    .font(.body)
                Spacer()
                Text(sourceType.iconName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    .padding()
}

#Preview("Source Icons - Size Variations") {
    VStack(alignment: .leading, spacing: 16) {
        Text("Size Variations")
            .font(.headline)
        
        HStack(spacing: 20) {
            VStack {
                SourceIconView(sourceType: .friend, size: 12)
                Text("12pt")
                    .font(.caption2)
            }
            VStack {
                SourceIconView(sourceType: .newsletter, size: 16)
                Text("16pt")
                    .font(.caption2)
            }
            VStack {
                SourceIconView(sourceType: .instagram, size: 20)
                Text("20pt")
                    .font(.caption2)
            }
            VStack {
                SourceIconView(sourceType: .tiktok, size: 24)
                Text("24pt")
                    .font(.caption2)
            }
        }
    }
    .padding()
}

#Preview("Source Icons - In List Context") {
    List {
        ForEach(SourceType.allCases, id: \.self) { sourceType in
            HStack(spacing: 8) {
                SourceIconView(sourceType: sourceType)
                Text("Restaurant Name")
                    .font(.body)
                Spacer()
                Text(sourceType.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
