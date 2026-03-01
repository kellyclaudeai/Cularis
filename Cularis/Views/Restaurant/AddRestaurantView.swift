//
//  AddRestaurantView.swift
//  Cularis
//
//  Add Restaurant form shell with navigation, dismiss, and save actions
//  Story 2.1: UI Shell for professional restaurant data entry
//

import SwiftUI
import SwiftData

/// Add Restaurant form with professional fields for food writers and critics
///
/// Features:
/// - Navigation title "Add Restaurant"
/// - Cancel button (top-left) with @Environment(\.dismiss)
/// - Save button (top-right, initially disabled)
/// - Form container for data entry fields
/// - Form validation state management
///
/// Designed per UX spec: Editorial Warmth palette, content-first layout
struct AddRestaurantView: View {
    
    // MARK: - Properties
    
    /// Optional restaurant to edit (nil for create mode)
    let restaurant: Restaurant?
    
    // MARK: - Environment
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // MARK: - Computed Properties
    
    /// Whether this view is in edit mode (true) or create mode (false)
    private var isEditMode: Bool {
        restaurant != nil
    }
    
    // MARK: - Form State
    
    @State private var name: String = ""
    @State private var selectedCuisines: Set<String> = []
    @State private var neighborhood: String = ""
    @State private var city: String = ""
    @State private var coverageStatus: CoverageStatus = .wantToVisit
    @State private var sourceType: SourceType? = nil
    @State private var sourceDetail: String = ""
    @State private var editorialNotes: String = ""
    @State private var tags: [String] = []
    @State private var currentTagInput: String = ""
    
    // MARK: - Validation State
    
    @State private var isFormValid: Bool = false
    @State private var nameError: String? = nil
    @State private var tagError: String? = nil
    
    // MARK: - Save State
    
    @State private var isSaving: Bool = false
    
    // MARK: - Error Handling
    
    @State private var showErrorAlert: Bool = false
    @State private var errorMessage: String = ""
    @State private var retryAction: (() -> Void)? = nil
    
    // MARK: - Constants
    
    private let availableCuisines = [
        "Italian", "French", "Japanese", "Mexican", "American",
        "Mediterranean", "Thai", "Indian", "Chinese", "Other"
    ]
    
    // MARK: - Initialization
    
    /// Initialize AddRestaurantView for create or edit mode
    /// - Parameter restaurant: Optional restaurant to edit (nil for create mode)
    init(restaurant: Restaurant? = nil) {
        self.restaurant = restaurant
        
        // Pre-fill form fields if editing
        if let restaurant = restaurant {
            _name = State(initialValue: restaurant.name)
            _selectedCuisines = State(initialValue: Set(restaurant.cuisineTypes))
            _neighborhood = State(initialValue: restaurant.neighborhood ?? "")
            _city = State(initialValue: restaurant.city)
            _coverageStatus = State(initialValue: restaurant.coverageStatus)
            _sourceType = State(initialValue: restaurant.sourceType)
            _sourceDetail = State(initialValue: restaurant.sourceDetail ?? "")
            _editorialNotes = State(initialValue: restaurant.editorialNotes ?? "")
            _tags = State(initialValue: restaurant.tags)
            // Set form as valid since we're loading existing data
            _isFormValid = State(initialValue: true)
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            Form {
                basicInfoSection
                coverageSection
                sourceSection
                notesSection
                tagsSection
            }
            .navigationTitle(isEditMode ? "Edit Restaurant" : "Add Restaurant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    cancelButton
                }
                ToolbarItem(placement: .confirmationAction) {
                    saveButton
                }
            }
            .onChange(of: name) { validateForm() }
            .onChange(of: selectedCuisines) { validateForm() }
            .alert("Error Saving Restaurant", isPresented: $showErrorAlert) {
                if let retry = retryAction {
                    Button("Retry") {
                        retry()
                    }
                }
                Button("Cancel", role: .cancel) {
                    retryAction = nil
                }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    // MARK: - Form Sections
    
    /// Section 1: Basic restaurant information (name, cuisine, location)
    private var basicInfoSection: some View {
        Section {
            // Restaurant name (required)
            VStack(alignment: .leading, spacing: 4) {
                TextField("Restaurant Name *", text: $name, prompt: Text("e.g., Chez Panisse"))
                    .autocorrectionDisabled()
                
                if let error = nameError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            
            // Cuisine types (multi-select chips)
            cuisineTypesField
            
            // Location fields
            TextField("Neighborhood", text: $neighborhood, prompt: Text("e.g., North Beach"))
                .autocorrectionDisabled()
            
            TextField("City", text: $city, prompt: Text("e.g., San Francisco"))
                .autocorrectionDisabled()
        } header: {
            Text("Basic Info")
        } footer: {
            Text("* Required field")
                .font(.caption)
        }
    }
    
    /// Cuisine types multi-select field with tappable chips
    private var cuisineTypesField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Cuisine")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                if selectedCuisines.isEmpty {
                    Text("(recommended)")
                        .font(.caption)
                        .foregroundStyle(.secondary.opacity(0.7))
                }
            }
            
            // Wrap chips in flexible flow layout
            FlowLayout(spacing: 8) {
                ForEach(availableCuisines, id: \.self) { cuisine in
                    CuisineChip(
                        title: cuisine,
                        isSelected: selectedCuisines.contains(cuisine),
                        action: {
                            toggleCuisine(cuisine)
                        }
                    )
                }
            }
        }
    }
    
    /// Section 2: Coverage status (workflow stage)
    private var coverageSection: some View {
        Section("Coverage") {
            Picker("Status", selection: $coverageStatus) {
                ForEach(CoverageStatus.allCases, id: \.self) { status in
                    Text(status.displayName).tag(status)
                }
            }
            .pickerStyle(.menu)
        }
    }
    
    /// Section 3: Source attribution (who recommended, where found)
    private var sourceSection: some View {
        Section("Source") {
            SourceTypePicker(label: "Source Type", selectedSource: $sourceType)
            
            // Conditional detail field based on source type
            if let source = sourceType {
                VStack(alignment: .leading, spacing: 4) {
                    TextField(
                        sourceDetailPlaceholder(for: source),
                        text: $sourceDetail
                    )
                    .lineLimit(1)
                    .onChange(of: sourceDetail) { _, newValue in
                        // Enforce 200 character limit
                        if newValue.count > 200 {
                            sourceDetail = String(newValue.prefix(200))
                        }
                    }
                    
                    // Character count indicator (shown when close to limit)
                    if sourceDetail.count > 150 {
                        Text("\(sourceDetail.count)/200 characters")
                            .font(.caption)
                            .foregroundStyle(sourceDetail.count >= 200 ? .red : .secondary)
                    }
                }
            }
        }
    }
    
    /// Section 4: Editorial notes (multi-line text editor with 500 char limit)
    private var notesSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                TextEditor(text: $editorialNotes)
                    .frame(height: 120)
                    .overlay(alignment: .topLeading) {
                        if editorialNotes.isEmpty {
                            Text("Why you saved this, what to try, who recommended it...")
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 8)
                                .allowsHitTesting(false)
                        }
                    }
                    .onChange(of: editorialNotes) { _, newValue in
                        // Enforce 500 character limit
                        if newValue.count > 500 {
                            editorialNotes = String(newValue.prefix(500))
                        }
                    }
                
                // Character counter
                HStack {
                    Spacer()
                    Text("\(editorialNotes.count)/500")
                        .font(.caption)
                        .foregroundStyle(editorialNotes.count >= 500 ? .red : .secondary)
                }
            }
        } header: {
            Text("Editorial Notes")
        } footer: {
            Text("Optional. Your thoughts, recommendations, and context.")
                .font(.caption)
        }
    }
    
    /// Section 5: Tags with chip display and validation
    private var tagsSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                // Tag input field with Add button
                HStack(spacing: 8) {
                    TextField("Add tag", text: $currentTagInput)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .onChange(of: currentTagInput) { _, _ in
                            // Clear error when user starts typing
                            tagError = nil
                        }
                        .onSubmit {
                            addTag()
                        }
                    
                    Button("Add") {
                        addTag()
                    }
                    .disabled(currentTagInput.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                
                // Validation error
                if let error = tagError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
                
                // Tag chips display
                if !tags.isEmpty {
                    FlowLayout(spacing: 8) {
                        ForEach(tags, id: \.self) { tag in
                            TagChip(title: tag) {
                                removeTag(tag)
                            }
                        }
                    }
                    .padding(.top, 4)
                }
            }
        } header: {
            Text("Tags")
        } footer: {
            Text("Optional. Tap a tag to remove. Max 20 tags, 1-50 characters each.")
                .font(.caption)
        }
    }
    
    // MARK: - Toolbar Buttons
    
    /// Cancel button (dismisses sheet without saving)
    private var cancelButton: some View {
        Button("Cancel") {
            dismiss()
        }
    }
    
    /// Save button (disabled until form is valid or while saving)
    private var saveButton: some View {
        Button {
            Task {
                await saveRestaurant()
            }
        } label: {
            if isSaving {
                ProgressView()
                    .progressViewStyle(.circular)
            } else {
                Text("Save")
            }
        }
        .disabled(!isFormValid || isSaving)
    }
    
    // MARK: - Actions
    
    /// Toggle cuisine selection
    private func toggleCuisine(_ cuisine: String) {
        if selectedCuisines.contains(cuisine) {
            selectedCuisines.remove(cuisine)
        } else {
            selectedCuisines.insert(cuisine)
        }
    }
    
    /// Add a tag with validation
    private func addTag() {
        let trimmedTag = currentTagInput.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validation: empty
        guard !trimmedTag.isEmpty else {
            return
        }
        
        // Validation: length (1-50 chars)
        guard trimmedTag.count >= 1 && trimmedTag.count <= 50 else {
            tagError = "Tags must be 1-50 characters"
            return
        }
        
        // Validation: no duplicates (case-insensitive)
        let lowercasedTag = trimmedTag.lowercased()
        guard !tags.contains(where: { $0.lowercased() == lowercasedTag }) else {
            tagError = "Tag already added"
            return
        }
        
        // Validation: max 20 tags
        guard tags.count < 20 else {
            tagError = "Maximum 20 tags allowed"
            return
        }
        
        // Add tag and clear input
        tags.append(trimmedTag)
        currentTagInput = ""
        tagError = nil
    }
    
    /// Remove a tag
    private func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
        tagError = nil
    }
    
    /// Validate form and update isFormValid state
    /// Required fields: name (2-100 chars)
    /// Optional: cuisine (recommended), neighborhood, city
    private func validateForm() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate name
        if trimmedName.isEmpty {
            nameError = "Name is required"
            isFormValid = false
            return
        } else if trimmedName.count < 2 {
            nameError = "Name must be at least 2 characters"
            isFormValid = false
            return
        } else if trimmedName.count > 100 {
            nameError = "Name must be 100 characters or less"
            isFormValid = false
            return
        } else {
            nameError = nil
        }
        
        // Form is valid if name passes all validations
        isFormValid = true
    }
    
    /// Save restaurant using RestaurantStore (create or update based on mode)
    private func saveRestaurant() async {
        // Set loading state
        isSaving = true
        
        // Trim all input fields
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNeighborhood = neighborhood.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = editorialNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedSourceDetail = sourceDetail.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Initialize store
        let store = RestaurantStore(modelContext: modelContext)
        
        do {
            if let existingRestaurant = restaurant {
                // Edit mode: update existing restaurant
                existingRestaurant.name = trimmedName
                existingRestaurant.cuisineTypes = Array(selectedCuisines)
                existingRestaurant.neighborhood = trimmedNeighborhood.isEmpty ? nil : trimmedNeighborhood
                existingRestaurant.city = trimmedCity.isEmpty ? "Unknown" : trimmedCity
                existingRestaurant.coverageStatus = coverageStatus
                existingRestaurant.sourceType = sourceType
                existingRestaurant.sourceDetail = trimmedSourceDetail.isEmpty ? nil : trimmedSourceDetail
                existingRestaurant.editorialNotes = trimmedNotes.isEmpty ? nil : trimmedNotes
                existingRestaurant.tags = tags
                
                try store.update(existingRestaurant)
            } else {
                // Create mode: create new restaurant
                let newRestaurant = Restaurant(
                    userId: UUID(), // Placeholder - will use real userId from AuthStore (Story 3.x)
                    name: trimmedName,
                    cuisineTypes: Array(selectedCuisines),
                    neighborhood: trimmedNeighborhood.isEmpty ? nil : trimmedNeighborhood,
                    city: trimmedCity.isEmpty ? "Unknown" : trimmedCity, // Default city if empty
                    coverageStatus: coverageStatus,
                    sourceType: sourceType,
                    sourceDetail: trimmedSourceDetail.isEmpty ? nil : trimmedSourceDetail,
                    editorialNotes: trimmedNotes.isEmpty ? nil : trimmedNotes,
                    tags: tags,
                    dateSaved: Date.now, // Current timestamp
                    createdAt: Date.now,
                    updatedAt: Date.now
                )
                
                // Ensure needsSync is true (set in Restaurant init by default)
                newRestaurant.needsSync = true
                
                try store.create(newRestaurant)
            }
            
            // Success: haptic feedback
            #if os(iOS)
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            #endif
            
            // Clear loading state
            isSaving = false
            
            // Dismiss the sheet
            dismiss()
            
        } catch {
            // Clear loading state
            isSaving = false
            
            // Show error alert with retry option
            errorMessage = error.localizedDescription
            retryAction = {
                Task {
                    await self.saveRestaurant()
                }
            }
            showErrorAlert = true
        }
    }
    
    /// Get placeholder text for source detail field based on source type
    private func sourceDetailPlaceholder(for sourceType: SourceType) -> String {
        switch sourceType {
        case .friend:
            return "Which friend recommended this?"
        case .newsletter:
            return "Newsletter name or issue"
        case .instagram:
            return "Instagram account or post"
        case .tiktok:
            return "TikTok account or video"
        case .pressTrip:
            return "Press trip or event name"
        case .other:
            return "Source details"
        }
    }
}

// MARK: - Supporting Views

/// Tappable cuisine chip with selected/unselected states
private struct CuisineChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    isSelected
                        ? Color.accentColor
                        : Color.clear
                )
                .foregroundStyle(
                    isSelected
                        ? Color.white
                        : Color.primary
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(
                            isSelected ? Color.clear : Color.secondary.opacity(0.3),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

/// Tag chip with wine-red border and tap-to-remove functionality
private struct TagChip: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.clear)
                .foregroundStyle(Color.primary)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(Color(hex: "8B2635"), lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }
}

/// Helper extension for hex colors
private extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6: // RGB (24-bit)
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: 1
        )
    }
}

/// Flow layout for wrapping chips (simple implementation)
/// For production, consider using SwiftUI Layout protocol (iOS 16+)
private struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            let position = result.positions[index]
            let finalPosition = CGPoint(x: position.x + bounds.minX, y: position.y + bounds.minY)
            subview.place(at: finalPosition, proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var positions: [CGPoint] = []
        var size: CGSize = .zero
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > maxWidth && x > 0 {
                    // Move to next line
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: x, y: y))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }
            
            self.size = CGSize(
                width: maxWidth,
                height: y + lineHeight
            )
        }
    }
}

// MARK: - Preview

#Preview("Add Restaurant - Empty") {
    AddRestaurantView()
}

#Preview("Add Restaurant - Populated") {
    struct PreviewWrapper: View {
        @State private var name = "Chez Panisse"
        @State private var city = "Berkeley"
        
        var body: some View {
            AddRestaurantView()
        }
    }
    
    return PreviewWrapper()
}
