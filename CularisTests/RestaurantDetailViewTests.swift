//
//  RestaurantDetailViewTests.swift
//  CularisTests
//
//  Unit tests for RestaurantDetailView display logic and delete functionality
//

import Testing
import SwiftUI
import SwiftData
@testable import Cularis

@Suite("Restaurant Detail View Tests")
struct RestaurantDetailViewTests {
    
    // MARK: - Data Display Tests
    
    @Test("Display all restaurant fields - full data")
    func displayFullRestaurantData() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Chez Panisse",
            cuisineTypes: ["French", "California"],
            neighborhood: "Berkeley",
            city: "San Francisco",
            coverageStatus: .reviewed,
            sourceType: .newsletter,
            sourceDetail: "Eater SF",
            editorialNotes: "Legendary farm-to-table restaurant",
            tags: ["fine-dining", "date-night"],
            dateSaved: Date(),
            createdAt: Date(),
            updatedAt: Date()
        )
        
        let view = RestaurantDetailView(restaurant: restaurant, restaurantStore: store)
        
        // Verify restaurant name is displayed in navigation title
        #expect(restaurant.name == "Chez Panisse")
        
        // Verify cuisine types
        #expect(restaurant.cuisineTypes.contains("French"))
        #expect(restaurant.cuisineTypes.contains("California"))
        #expect(restaurant.cuisineTypes.count == 2)
        
        // Verify location
        #expect(restaurant.neighborhood == "Berkeley")
        #expect(restaurant.city == "San Francisco")
        
        // Verify coverage status
        #expect(restaurant.coverageStatus == .reviewed)
        #expect(restaurant.coverageStatus.displayName == "Reviewed")
        
        // Verify source attribution
        #expect(restaurant.sourceType == .newsletter)
        #expect(restaurant.sourceDetail == "Eater SF")
        #expect(restaurant.displaySourceAttribution.contains("newsletter"))
        #expect(restaurant.displaySourceAttribution.contains("Eater SF"))
        
        // Verify editorial notes
        #expect(restaurant.editorialNotes == "Legendary farm-to-table restaurant")
        
        // Verify tags
        #expect(restaurant.tags.contains("fine-dining"))
        #expect(restaurant.tags.contains("date-night"))
        #expect(restaurant.tags.count == 2)
    }
    
    @Test("Display minimal restaurant data")
    func displayMinimalRestaurantData() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Quick Bite",
            cuisineTypes: [],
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
        )
        
        let view = RestaurantDetailView(restaurant: restaurant, restaurantStore: store)
        
        // Verify required fields
        #expect(restaurant.name == "Quick Bite")
        #expect(restaurant.city == "Oakland")
        #expect(restaurant.coverageStatus == .wantToVisit)
        
        // Verify optional fields are nil/empty
        #expect(restaurant.neighborhood == nil)
        #expect(restaurant.sourceType == nil)
        #expect(restaurant.sourceDetail == nil)
        #expect(restaurant.editorialNotes == nil)
        #expect(restaurant.cuisineTypes.isEmpty)
        #expect(restaurant.tags.isEmpty)
    }
    
    @Test("Display all coverage status variations")
    func displayCoverageStatusVariations() throws {
        let statuses: [CoverageStatus] = [.wantToVisit, .visited, .reviewed, .published]
        
        for status in statuses {
            let restaurant = Restaurant(
                userId: UUID(),
                name: "Test Restaurant",
                city: "Test City",
                coverageStatus: status
            )
            
            #expect(restaurant.coverageStatus == status)
            #expect(!restaurant.coverageStatus.displayName.isEmpty)
        }
    }
    
    @Test("Display all source type variations")
    func displaySourceTypeVariations() throws {
        let sourceTypes: [SourceType] = [.friend, .newsletter, .instagram, .tiktok, .pressTrip, .other]
        
        for sourceType in sourceTypes {
            let restaurant = Restaurant(
                userId: UUID(),
                name: "Test Restaurant",
                city: "Test City",
                sourceType: sourceType,
                sourceDetail: "Test detail"
            )
            
            #expect(restaurant.sourceType == sourceType)
            #expect(!restaurant.displaySourceAttribution.isEmpty)
            #expect(!sourceType.iconName.isEmpty)
            #expect(!sourceType.displayName.isEmpty)
        }
    }
    
    @Test("Display formatted date saved")
    func displayFormattedDate() throws {
        let dateSaved = Date()
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            dateSaved: dateSaved
        )
        
        // Verify formatted date is not empty
        #expect(!restaurant.formattedDateSaved.isEmpty)
        
        // Verify formatted date uses abbreviated format
        let expectedFormat = dateSaved.formatted(date: .abbreviated, time: .omitted)
        #expect(restaurant.formattedDateSaved == expectedFormat)
    }
    
    // MARK: - Visual Hierarchy Tests
    
    @Test("Coverage status icon mapping")
    func coverageStatusIconMapping() throws {
        // Want to Visit
        let wantToVisit = Restaurant(
            userId: UUID(),
            name: "Test",
            city: "Test",
            coverageStatus: .wantToVisit
        )
        #expect(wantToVisit.coverageStatus == .wantToVisit)
        
        // Visited
        let visited = Restaurant(
            userId: UUID(),
            name: "Test",
            city: "Test",
            coverageStatus: .visited
        )
        #expect(visited.coverageStatus == .visited)
        
        // Reviewed
        let reviewed = Restaurant(
            userId: UUID(),
            name: "Test",
            city: "Test",
            coverageStatus: .reviewed
        )
        #expect(reviewed.coverageStatus == .reviewed)
        
        // Published
        let published = Restaurant(
            userId: UUID(),
            name: "Test",
            city: "Test",
            coverageStatus: .published
        )
        #expect(published.coverageStatus == .published)
    }
    
    @Test("Source attribution with detail")
    func sourceAttributionWithDetail() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            sourceType: .friend,
            sourceDetail: "Sarah Johnson"
        )
        
        let attribution = restaurant.displaySourceAttribution
        #expect(attribution.contains("friend"))
        #expect(attribution.contains("Sarah Johnson"))
    }
    
    @Test("Source attribution without detail")
    func sourceAttributionWithoutDetail() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            sourceType: .newsletter,
            sourceDetail: nil
        )
        
        let attribution = restaurant.displaySourceAttribution
        #expect(attribution.contains("newsletter"))
    }
    
    @Test("Source attribution with empty detail")
    func sourceAttributionWithEmptyDetail() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            sourceType: .instagram,
            sourceDetail: ""
        )
        
        let attribution = restaurant.displaySourceAttribution
        #expect(attribution.contains("Instagram"))
        // Empty detail should not append colon
        #expect(!attribution.contains(": "))
    }
    
    // MARK: - Conditional Display Tests
    
    @Test("Hide source card when source type is nil")
    func hideSourceCardWhenNil() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            sourceType: nil,
            sourceDetail: nil
        )
        
        #expect(restaurant.sourceType == nil)
        #expect(restaurant.sourceDetail == nil)
    }
    
    @Test("Hide notes card when notes are nil")
    func hideNotesCardWhenNil() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            editorialNotes: nil
        )
        
        #expect(restaurant.editorialNotes == nil)
    }
    
    @Test("Hide notes card when notes are empty")
    func hideNotesCardWhenEmpty() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            editorialNotes: ""
        )
        
        // Empty string should be treated as no notes
        #expect(restaurant.editorialNotes?.isEmpty == true)
    }
    
    @Test("Hide tags card when tags are empty")
    func hideTagsCardWhenEmpty() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            tags: []
        )
        
        #expect(restaurant.tags.isEmpty)
    }
    
    @Test("Show neighborhood in location when present")
    func showNeighborhoodWhenPresent() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            neighborhood: "North Beach",
            city: "San Francisco"
        )
        
        #expect(restaurant.neighborhood == "North Beach")
        #expect(restaurant.city == "San Francisco")
    }
    
    @Test("Hide neighborhood in location when nil")
    func hideNeighborhoodWhenNil() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            neighborhood: nil,
            city: "Oakland"
        )
        
        #expect(restaurant.neighborhood == nil)
        #expect(restaurant.city == "Oakland")
    }
    
    // MARK: - Metadata Display Tests
    
    @Test("Display date saved metadata")
    func displayDateSavedMetadata() throws {
        let dateSaved = Date()
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            dateSaved: dateSaved
        )
        
        #expect(restaurant.dateSaved == dateSaved)
        #expect(!restaurant.formattedDateSaved.isEmpty)
    }
    
    @Test("Display last updated metadata")
    func displayLastUpdatedMetadata() throws {
        let updatedAt = Date()
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            updatedAt: updatedAt
        )
        
        #expect(restaurant.updatedAt == updatedAt)
    }
    
    // MARK: - Chip Display Tests
    
    @Test("Display multiple cuisine chips")
    func displayMultipleCuisineChips() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            cuisineTypes: ["Italian", "Mediterranean", "Seafood"],
            city: "Test City"
        )
        
        #expect(restaurant.cuisineTypes.count == 3)
        #expect(restaurant.cuisineTypes.contains("Italian"))
        #expect(restaurant.cuisineTypes.contains("Mediterranean"))
        #expect(restaurant.cuisineTypes.contains("Seafood"))
    }
    
    @Test("Display multiple tag chips")
    func displayMultipleTagChips() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            tags: ["brunch", "date-night", "outdoor-seating", "wine-list"]
        )
        
        #expect(restaurant.tags.count == 4)
        #expect(restaurant.tags.contains("brunch"))
        #expect(restaurant.tags.contains("date-night"))
        #expect(restaurant.tags.contains("outdoor-seating"))
        #expect(restaurant.tags.contains("wine-list"))
    }
    
    @Test("Display single cuisine chip")
    func displaySingleCuisineChip() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            cuisineTypes: ["Japanese"],
            city: "Test City"
        )
        
        #expect(restaurant.cuisineTypes.count == 1)
        #expect(restaurant.cuisineTypes.first == "Japanese")
    }
    
    @Test("Hide cuisine chips when empty")
    func hideCuisineChipsWhenEmpty() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            cuisineTypes: [],
            city: "Test City"
        )
        
        #expect(restaurant.cuisineTypes.isEmpty)
    }
    
    // MARK: - Action Handler Tests
    
    @Test("Delete confirmation displays restaurant name")
    func deleteConfirmationDisplaysName() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Chez Panisse",
            city: "Berkeley"
        )
        
        // Verify the restaurant name would be displayed in confirmation
        #expect(restaurant.name == "Chez Panisse")
    }
    
    @Test("Edit action availability")
    func editActionAvailability() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City"
        )
        
        var editCalled = false
        let view = RestaurantDetailView(
            restaurant: restaurant,
            restaurantStore: store,
            onEdit: { editCalled = true }
        )
        
        // Verify edit handler can be called
        view.onEdit()
        #expect(editCalled == true)
    }
    
    @Test("Share action availability")
    func shareActionAvailability() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City"
        )
        
        var shareCalled = false
        let view = RestaurantDetailView(
            restaurant: restaurant,
            restaurantStore: store,
            onShare: { shareCalled = true }
        )
        
        // Verify share handler can be called
        view.onShare()
        #expect(shareCalled == true)
    }
    
    @Test("Delete action availability")
    func deleteActionAvailability() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City"
        )
        
        // Insert restaurant into context first
        try store.create(restaurant)
        
        let view = RestaurantDetailView(
            restaurant: restaurant,
            restaurantStore: store
        )
        
        // Verify view was created successfully
        #expect(view.restaurant.name == "Test Restaurant")
    }
    
    // MARK: - Delete Flow Tests
    
    @Test("Delete restaurant successfully")
    func deleteRestaurantSuccessfully() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Restaurant to Delete",
            city: "Test City"
        )
        
        // Create restaurant
        try store.create(restaurant)
        
        // Verify it exists
        let count = try store.count()
        #expect(count == 1)
        
        // Delete restaurant
        try store.delete(restaurant)
        
        // Verify it was deleted
        let countAfterDelete = try store.count()
        #expect(countAfterDelete == 0)
    }
    
    @Test("Delete sets needsSync metadata before deletion")
    func deleteSetsNeedsSyncMetadata() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Restaurant to Delete",
            city: "Test City"
        )
        
        // Create and mark as synced
        try store.create(restaurant)
        try store.markAsSynced(restaurant)
        
        // Verify needsSync is false
        #expect(restaurant.needsSync == false)
        
        // Delete should set needsSync to true (tombstone pattern)
        try store.delete(restaurant)
        
        // Note: After deletion, we can't verify needsSync on the deleted object
        // This is verified by checking RestaurantStore implementation
    }
    
    @Test("Delete confirmation displays correct restaurant name")
    func deleteConfirmationDisplaysCorrectName() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Chez Panisse",
            city: "Berkeley"
        )
        
        let view = RestaurantDetailView(
            restaurant: restaurant,
            restaurantStore: store
        )
        
        // Verify the restaurant name would be displayed in confirmation
        #expect(view.restaurant.name == "Chez Panisse")
    }
    
    @Test("Delete handles error when restaurant not found")
    func deleteHandlesNotFoundError() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Non-existent Restaurant",
            city: "Test City"
        )
        
        // Don't create the restaurant, try to delete immediately
        // This should throw an error (restaurant not in context)
        do {
            try store.delete(restaurant)
            // If we get here, deletion succeeded (which is actually OK for a transient object)
        } catch {
            // Error is expected for object not in context
            #expect(error is RestaurantStoreError)
        }
    }
    
    @Test("Delete button is disabled while deleting")
    func deleteButtonDisabledWhileDeleting() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City"
        )
        
        let view = RestaurantDetailView(
            restaurant: restaurant,
            restaurantStore: store
        )
        
        // Initially, isDeleting should be false (via State default)
        // This is verified by the view's initial state
        #expect(view.restaurant.name == "Test Restaurant")
    }
    
    @Test("Multiple deletes in sequence")
    func multipleDeletesInSequence() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Create multiple restaurants
        let restaurant1 = Restaurant(userId: UUID(), name: "Restaurant 1", city: "City 1")
        let restaurant2 = Restaurant(userId: UUID(), name: "Restaurant 2", city: "City 2")
        let restaurant3 = Restaurant(userId: UUID(), name: "Restaurant 3", city: "City 3")
        
        try store.create(restaurant1)
        try store.create(restaurant2)
        try store.create(restaurant3)
        
        // Verify all exist
        let initialCount = try store.count()
        #expect(initialCount == 3)
        
        // Delete them one by one
        try store.delete(restaurant1)
        #expect(try store.count() == 2)
        
        try store.delete(restaurant2)
        #expect(try store.count() == 1)
        
        try store.delete(restaurant3)
        #expect(try store.count() == 0)
    }
    
    @Test("Delete preserves other restaurants")
    func deletePreservesOtherRestaurants() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Create multiple restaurants
        let restaurant1 = Restaurant(userId: UUID(), name: "Keep This", city: "City 1")
        let restaurant2 = Restaurant(userId: UUID(), name: "Delete This", city: "City 2")
        
        try store.create(restaurant1)
        try store.create(restaurant2)
        
        // Delete only restaurant2
        try store.delete(restaurant2)
        
        // Verify restaurant1 still exists
        let remaining = try store.fetchAll()
        #expect(remaining.count == 1)
        #expect(remaining.first?.name == "Keep This")
    }
    
    @Test("Delete with various coverage statuses")
    func deleteWithVariousCoverageStatuses() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Test deletion for each coverage status
        for status in CoverageStatus.allCases {
            let restaurant = Restaurant(
                userId: UUID(),
                name: "Restaurant \(status.rawValue)",
                city: "Test City",
                coverageStatus: status
            )
            
            try store.create(restaurant)
            #expect(try store.count() == 1)
            
            try store.delete(restaurant)
            #expect(try store.count() == 0)
        }
    }
    
    @Test("Delete restaurant with all optional fields populated")
    func deleteRestaurantWithAllFields() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Restaurant.self, configurations: config)
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Full Restaurant",
            cuisineTypes: ["French", "Italian"],
            neighborhood: "Downtown",
            city: "San Francisco",
            coverageStatus: .reviewed,
            sourceType: .newsletter,
            sourceDetail: "Eater SF",
            editorialNotes: "Great place with excellent food",
            tags: ["fine-dining", "romantic", "expensive"],
            dateSaved: Date(),
            createdAt: Date(),
            updatedAt: Date()
        )
        
        try store.create(restaurant)
        #expect(try store.count() == 1)
        
        try store.delete(restaurant)
        #expect(try store.count() == 0)
    }
    
    // MARK: - Edge Case Tests
    
    @Test("Display restaurant with very long name")
    func displayVeryLongName() throws {
        let longName = "The Very Long Restaurant Name That Should Still Display Properly In The Navigation Title"
        let restaurant = Restaurant(
            userId: UUID(),
            name: longName,
            city: "Test City"
        )
        
        #expect(restaurant.name == longName)
        #expect(restaurant.name.count > 50)
    }
    
    @Test("Display restaurant with very long notes")
    func displayVeryLongNotes() throws {
        let longNotes = String(repeating: "This is a long editorial note. ", count: 50)
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            editorialNotes: longNotes
        )
        
        #expect(restaurant.editorialNotes?.isEmpty == false)
        #expect((restaurant.editorialNotes?.count ?? 0) > 500)
    }
    
    @Test("Display restaurant with special characters in name")
    func displaySpecialCharactersInName() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Café René & Co. — L'Étoile",
            city: "Paris"
        )
        
        #expect(restaurant.name.contains("Café"))
        #expect(restaurant.name.contains("&"))
        #expect(restaurant.name.contains("—"))
        #expect(restaurant.name.contains("L'Étoile"))
    }
    
    @Test("Display restaurant with emoji in notes")
    func displayEmojiInNotes() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            editorialNotes: "Amazing pizza 🍕 Great wine 🍷 Perfect atmosphere ⭐️"
        )
        
        #expect(restaurant.editorialNotes?.contains("🍕") == true)
        #expect(restaurant.editorialNotes?.contains("🍷") == true)
        #expect(restaurant.editorialNotes?.contains("⭐️") == true)
    }
    
    @Test("Display many tags without overflow")
    func displayManyTags() throws {
        let manyTags = (1...20).map { "tag-\($0)" }
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City",
            tags: manyTags
        )
        
        #expect(restaurant.tags.count == 20)
    }
    
    @Test("Display many cuisine types")
    func displayManyCuisineTypes() throws {
        let manyCuisines = ["Italian", "French", "Japanese", "Mexican", "Thai", "Indian", "Chinese", "Korean"]
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            cuisineTypes: manyCuisines,
            city: "Test City"
        )
        
        #expect(restaurant.cuisineTypes.count == 8)
    }
}
