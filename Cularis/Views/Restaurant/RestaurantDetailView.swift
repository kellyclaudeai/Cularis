//
//  RestaurantDetailView.swift
//  Cularis
//
//  SwiftUI view for displaying a single restaurant's complete information
//

import SwiftUI
import SwiftData

/// Detailed view for displaying a single restaurant with all professional fields
///
/// Displays:
/// - Hero info (name, basic details)
/// - Professional fields (cuisine, coverage status, source attribution)
/// - Editorial notes
/// - Tags
/// - Metadata (date saved, last updated)
///
/// Provides:
/// - Edit navigation
/// - Share functionality
/// - Delete action with confirmation
struct RestaurantDetailView: View {
    
    // MARK: - Properties
    
    /// Restaurant to display
    let restaurant: Restaurant
    
    /// Restaurant store for delete operations
    let restaurantStore: RestaurantStore
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    /// Edit sheet presentation state
    @State private var showEditSheet = false
    
    /// Delete confirmation dialog state
    @State private var showDeleteConfirmation = false
    
    /// Error alert state
    @State private var showErrorAlert = false
    
    /// Current error message
    @State private var errorMessage: String?
    
    /// Deleting state
    @State private var isDeleting = false
    
    // MARK: - Body
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Hero section
                heroSection
                
                // Detail cards
                VStack(spacing: 16) {
                    basicInfoCard
                    coverageCard
                    
                    if restaurant.sourceType != nil {
                        sourceCard
                    }
                    
                    if let notes = restaurant.editorialNotes, !notes.isEmpty {
                        notesCard
                    }
                    
                    if !restaurant.tags.isEmpty {
                        tagsCard
                    }
                    
                    metadataCard
                }
                .padding(.horizontal)
                
                // Delete button
                deleteButton
                    .padding(.horizontal)
                    .padding(.bottom, 32)
            }
            .padding(.top, 16)
        }
        .background(backgroundColor)
        .navigationTitle(restaurant.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                HStack(spacing: 12) {
                    Button {
                        showEditSheet = true
                    } label: {
                        Image(systemName: "pencil")
                            .foregroundStyle(primaryColor)
                    }
                    
                    // Export button with format selection and share sheet
                    ExportButton(restaurants: [restaurant])
                        .foregroundStyle(.secondary)
                    
                    Button {
                        showDeleteConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(.red)
                    }
                    .disabled(isDeleting)
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            AddRestaurantView(restaurant: restaurant)
        }
        .confirmationDialog(
            "Delete \(restaurant.name)?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                Task {
                    await handleDelete()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
        .alert("Delete Failed", isPresented: $showErrorAlert, presenting: errorMessage) { _ in
            Button("Retry") {
                Task {
                    await handleDelete()
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }
    
    // MARK: - Hero Section
    
    private var heroSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(textMutedColor)
                .symbolRenderingMode(.hierarchical)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
    
    // MARK: - Basic Info Card
    
    private var basicInfoCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 12) {
                // Cuisine chips
                if !restaurant.cuisineTypes.isEmpty {
                    FlowLayout(spacing: 8) {
                        ForEach(restaurant.cuisineTypes, id: \.self) { cuisine in
                            CuisineChip(text: cuisine)
                        }
                    }
                }
                
                // Location
                HStack(spacing: 4) {
                    if let neighborhood = restaurant.neighborhood {
                        Text(neighborhood)
                        Text("·")
                    }
                    Text(restaurant.city)
                }
                .font(.body)
                .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Coverage Card
    
    private var coverageCard: some View {
        CardContainer {
            HStack(spacing: 12) {
                Image(systemName: coverageIconName)
                    .font(.system(size: 24))
                    .foregroundStyle(coverageColor)
                    .symbolRenderingMode(.hierarchical)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Coverage Status")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text(restaurant.coverageStatus.displayName)
                        .font(.body)
                        .fontWeight(.semibold)
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Source Card
    
    private var sourceCard: some View {
        CardContainer {
            HStack(spacing: 12) {
                if let sourceType = restaurant.sourceType {
                    SourceIconView(sourceType: sourceType, size: 24)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(sourceType.displayName)
                            .font(.body)
                            .fontWeight(.semibold)
                        
                        if let detail = restaurant.sourceDetail, !detail.isEmpty {
                            Text(detail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Notes Card
    
    private var notesCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 8) {
                Text("Editorial Notes")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if let notes = restaurant.editorialNotes {
                    Text(notes)
                        .font(.body)
                        .foregroundStyle(textColor)
                }
            }
        }
    }
    
    // MARK: - Tags Card
    
    private var tagsCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 12) {
                Text("Tags")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                FlowLayout(spacing: 8) {
                    ForEach(restaurant.tags, id: \.self) { tag in
                        TagChip(text: tag)
                    }
                }
            }
        }
    }
    
    // MARK: - Metadata Card
    
    private var metadataCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Date Saved")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(restaurant.formattedDateSaved)
                        .font(.caption)
                        .foregroundStyle(textMutedColor)
                }
                
                HStack {
                    Text("Last Updated")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(restaurant.updatedAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(textMutedColor)
                }
            }
        }
    }
    
    // MARK: - Delete Button
    
    private var deleteButton: some View {
        Button(role: .destructive) {
            showDeleteConfirmation = true
        } label: {
            Text("Delete Restaurant")
                .font(.body)
                .fontWeight(.medium)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .buttonStyle(.bordered)
        .tint(.red)
    }
    
    // MARK: - Delete Handler
    
    /// Handle restaurant deletion with error handling
    private func handleDelete() async {
        isDeleting = true
        errorMessage = nil
        
        do {
            try restaurantStore.delete(restaurant)
            // Dismiss on success
            dismiss()
        } catch {
            // Show error alert on failure
            errorMessage = error.localizedDescription
            showErrorAlert = true
        }
        
        isDeleting = false
    }
    
    // MARK: - Helper Properties
    
    private var coverageIconName: String {
        switch restaurant.coverageStatus {
        case .wantToVisit:
            return "bookmark.circle"
        case .visited:
            return "checkmark.circle.fill"
        case .reviewed:
            return "pencil.circle.fill"
        case .published:
            return "newspaper.circle.fill"
        }
    }
    
    private var coverageColor: Color {
        switch restaurant.coverageStatus {
        case .wantToVisit:
            return textMutedColor
        case .visited:
            return accentColor
        case .reviewed, .published:
            return primaryColor
        }
    }
    
    // MARK: - Design System Colors
    
    private var backgroundColor: Color {
        Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0)
    }
    
    private var surfaceColor: Color {
        Color(red: 0xFF / 255.0, green: 0xFF / 255.0, blue: 0xFF / 255.0)
    }
    
    private var primaryColor: Color {
        Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
    }
    
    private var accentColor: Color {
        Color(red: 0xC4 / 255.0, green: 0x97 / 255.0, blue: 0x3D / 255.0)
    }
    
    private var textColor: Color {
        Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
    }
    
    private var textMutedColor: Color {
        Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
    }
}

// MARK: - Card Container

/// Reusable card container with surface background and rounded corners
private struct CardContainer<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Cuisine Chip

/// Cuisine type chip with primary background
private struct CuisineChip: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
            )
            .cornerRadius(16)
    }
}

// MARK: - Tag Chip

/// Tag chip with border style
private struct TagChip: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundStyle(Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0),
                        lineWidth: 1
                    )
            )
    }
}

// MARK: - Flow Layout

/// Flow layout for wrapping chips horizontally
private struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        let width = proposal.width ?? .infinity
        
        for size in sizes {
            if currentX + size.width > width && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
        
        return CGSize(width: width, height: currentY + lineHeight)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var lineHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > bounds.maxX && currentX > bounds.minX {
                currentX = bounds.minX
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            
            subview.place(
                at: CGPoint(x: currentX, y: currentY),
                proposal: ProposedViewSize(size)
            )
            
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

// MARK: - Preview

#Preview("Restaurant Detail - Full Data") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Restaurant.self, configurations: config)
    let context = ModelContext(container)
    let store = RestaurantStore(modelContext: context)
    
    return NavigationStack {
        RestaurantDetailView(
            restaurant: Restaurant(
                userId: UUID(),
                name: "Chez Panisse",
                cuisineTypes: ["French", "California"],
                neighborhood: "Berkeley",
                city: "San Francisco",
                coverageStatus: .reviewed,
                sourceType: .newsletter,
                sourceDetail: "Eater SF",
                editorialNotes: "Alice Waters' legendary farm-to-table restaurant. Tuesday night is prix fixe — $125, worth every penny. Reservation required 4 weeks out.",
                tags: ["fine-dining", "berkeley", "date-night"],
                dateSaved: Date(),
                createdAt: Date(),
                updatedAt: Date()
            ),
            restaurantStore: store
        )
    }
}

#Preview("Restaurant Detail - Minimal Data") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Restaurant.self, configurations: config)
    let context = ModelContext(container)
    let store = RestaurantStore(modelContext: context)
    
    return NavigationStack {
        RestaurantDetailView(
            restaurant: Restaurant(
                userId: UUID(),
                name: "Quick Bite",
                cuisineTypes: ["American"],
                neighborhood: nil,
                city: "Oakland",
                coverageStatus: .wantToVisit,
                sourceType: nil,
                sourceDetail: nil,
                editorialNotes: nil,
                tags: [],
                dateSaved: Date(),
                createdAt: Date(),
                updatedAt: Date()
            ),
            restaurantStore: store
        )
    }
}

#Preview("Restaurant Detail - Various Statuses") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Restaurant.self, configurations: config)
    let context = ModelContext(container)
    let store = RestaurantStore(modelContext: context)
    
    return NavigationStack {
        List {
            ForEach([CoverageStatus.wantToVisit, .visited, .reviewed, .published], id: \.self) { status in
                NavigationLink(status.displayName) {
                    RestaurantDetailView(
                        restaurant: Restaurant(
                            userId: UUID(),
                            name: "Restaurant \(status.displayName)",
                            cuisineTypes: ["Italian"],
                            neighborhood: "Mission",
                            city: "San Francisco",
                            coverageStatus: status,
                            sourceType: .friend,
                            sourceDetail: "Sarah",
                            editorialNotes: "Great spot for \(status.rawValue)",
                            tags: ["casual", "popular"],
                            dateSaved: Date(),
                            createdAt: Date(),
                            updatedAt: Date()
                        ),
                        restaurantStore: store
                    )
                }
            }
        }
        .navigationTitle("Coverage Statuses")
    }
}
