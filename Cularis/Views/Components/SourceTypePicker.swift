//
//  SourceTypePicker.swift
//  Cularis
//
//  SwiftUI component for selecting how the user heard about a restaurant
//

import SwiftUI

/// Picker component for selecting a source type (how user heard about restaurant)
///
/// Features:
/// - Displays all 6 SourceType enum cases
/// - Icon + display name for each option
/// - Optional "None" selection (allows deselection)
/// - @Binding var selectedSource: SourceType?
/// - Menu-based UI for native iOS feel
struct SourceTypePicker: View {
    
    // MARK: - Properties
    
    /// Selected source type (optional, can be nil)
    @Binding var selectedSource: SourceType?
    
    /// Label text for the picker (default: "Source")
    let label: String
    
    // MARK: - Initialization
    
    /// Initialize source type picker
    /// - Parameters:
    ///   - label: Label text for the picker (default: "Source")
    ///   - selectedSource: Binding to the selected source type (optional)
    init(label: String = "Source", selectedSource: Binding<SourceType?>) {
        self.label = label
        self._selectedSource = selectedSource
    }
    
    // MARK: - Body
    
    var body: some View {
        Menu {
            // None option to allow deselection
            Button {
                selectedSource = nil
            } label: {
                Label("None", systemImage: "minus.circle")
            }
            
            Divider()
            
            // All SourceType cases
            ForEach(SourceType.allCases, id: \.self) { sourceType in
                Button {
                    selectedSource = sourceType
                } label: {
                    Label {
                        Text(sourceType.displayName)
                    } icon: {
                        Image(systemName: sourceType.iconName)
                    }
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text(label)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                if let selectedSource = selectedSource {
                    // Show selected source with icon
                    HStack(spacing: 6) {
                        SourceIconView(sourceType: selectedSource, size: 14)
                        Text(selectedSource.displayName)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    // Show placeholder when no selection
                    Text("Select…")
                        .foregroundStyle(.tertiary)
                }
                
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
    }
}

// MARK: - Preview

#Preview("Source Type Picker - Unselected") {
    @Previewable @State var selectedSource: SourceType? = nil
    
    Form {
        Section {
            SourceTypePicker(selectedSource: $selectedSource)
        } header: {
            Text("How did you hear about this restaurant?")
        }
        
        if let selectedSource = selectedSource {
            Section("Selection") {
                Text(selectedSource.displayName)
            }
        }
    }
}

#Preview("Source Type Picker - Selected") {
    @Previewable @State var selectedSource: SourceType? = .friend
    
    Form {
        Section {
            SourceTypePicker(selectedSource: $selectedSource)
        } header: {
            Text("How did you hear about this restaurant?")
        }
        
        if let selectedSource = selectedSource {
            Section("Selection") {
                HStack {
                    SourceIconView(sourceType: selectedSource)
                    Text(selectedSource.displayName)
                }
            }
        }
    }
}

#Preview("Source Type Picker - All States") {
    @Previewable @State var source1: SourceType? = nil
    @Previewable @State var source2: SourceType? = .friend
    @Previewable @State var source3: SourceType? = .newsletter
    @Previewable @State var source4: SourceType? = .instagram
    @Previewable @State var source5: SourceType? = .tiktok
    @Previewable @State var source6: SourceType? = .pressTrip
    @Previewable @State var source7: SourceType? = .other
    
    Form {
        Section("Various States") {
            SourceTypePicker(label: "Unselected", selectedSource: $source1)
            SourceTypePicker(label: "Friend", selectedSource: $source2)
            SourceTypePicker(label: "Newsletter", selectedSource: $source3)
            SourceTypePicker(label: "Instagram", selectedSource: $source4)
            SourceTypePicker(label: "TikTok", selectedSource: $source5)
            SourceTypePicker(label: "Press Trip", selectedSource: $source6)
            SourceTypePicker(label: "Other", selectedSource: $source7)
        }
    }
}

#Preview("Source Type Picker - Form Context") {
    @Previewable @State var restaurantName = "Le Bernardin"
    @Previewable @State var city = "New York"
    @Previewable @State var selectedSource: SourceType? = .newsletter
    @Previewable @State var sourceDetail = "Eater newsletter"
    
    NavigationStack {
        Form {
            Section("Restaurant Details") {
                TextField("Name", text: $restaurantName)
                TextField("City", text: $city)
            }
            
            Section("Source Attribution") {
                SourceTypePicker(selectedSource: $selectedSource)
                
                if selectedSource != nil {
                    TextField("Details (optional)", text: $sourceDetail)
                }
            }
        }
        .navigationTitle("Add Restaurant")
        .navigationBarTitleDisplayMode(.inline)
    }
}
