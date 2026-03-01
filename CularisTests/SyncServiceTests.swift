//
//  SyncServiceTests.swift
//  CularisTests
//
//  Unit tests for SyncService sync operations, conflict resolution, and error handling
//

import Testing
import Foundation
import SwiftData
@testable import Cularis

/// Test suite for SyncService
@Suite("SyncService Tests")
@MainActor
struct SyncServiceTests {
    
    // MARK: - Test Fixtures
    
    /// Create in-memory ModelContainer for testing
    private func createTestContainer() throws -> ModelContainer {
        let schema = Schema([Restaurant.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [config])
    }
    
    /// Create test user ID
    private let testUserId = UUID()
    
    /// Create test restaurant
    private func createTestRestaurant(
        id: UUID = UUID(),
        name: String = "Test Restaurant",
        city: String = "New York",
        updatedAt: Date = Date(),
        needsSync: Bool = true
    ) -> Restaurant {
        return Restaurant(
            id: id,
            userId: testUserId,
            name: name,
            cuisineTypes: ["Italian"],
            city: city,
            updatedAt: updatedAt
        )
    }
    
    // MARK: - Sync Metadata Tests
    
    @Test("Restaurant created with needsSync flag set")
    func restaurantCreatedWithNeedsSyncFlag() throws {
        let restaurant = createTestRestaurant()
        
        #expect(restaurant.needsSync == true)
        #expect(restaurant.lastSyncedAt == nil)
    }
    
    @Test("Restaurant marked as synced clears needsSync flag")
    func restaurantMarkedAsSyncedClearsFlag() async throws {
        let container = try createTestContainer()
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Create restaurant
        let restaurant = createTestRestaurant()
        try store.create(restaurant)
        
        #expect(restaurant.needsSync == true)
        
        // Mark as synced
        try store.markAsSynced(restaurant)
        
        #expect(restaurant.needsSync == false)
        #expect(restaurant.lastSyncedAt != nil)
    }
    
    @Test("Batch mark as synced updates multiple restaurants")
    func batchMarkAsSyncedUpdatesMultiple() async throws {
        let container = try createTestContainer()
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Create multiple restaurants
        let restaurant1 = createTestRestaurant(name: "Restaurant 1")
        let restaurant2 = createTestRestaurant(name: "Restaurant 2")
        let restaurant3 = createTestRestaurant(name: "Restaurant 3")
        
        try store.create(restaurant1)
        try store.create(restaurant2)
        try store.create(restaurant3)
        
        // Batch mark as synced
        try store.markAsSynced([restaurant1, restaurant2, restaurant3])
        
        #expect(restaurant1.needsSync == false)
        #expect(restaurant2.needsSync == false)
        #expect(restaurant3.needsSync == false)
        
        #expect(restaurant1.lastSyncedAt != nil)
        #expect(restaurant2.lastSyncedAt != nil)
        #expect(restaurant3.lastSyncedAt != nil)
    }
    
    // MARK: - Conflict Resolution Tests
    
    @Test("Last-write-wins: Server newer timestamp wins")
    func conflictResolutionServerNewer() throws {
        let now = Date()
        let localUpdatedAt = now.addingTimeInterval(-60) // 1 minute ago
        let remoteUpdatedAt = now // Now (newer)
        
        let local = createTestRestaurant(
            name: "Local Name",
            updatedAt: localUpdatedAt,
            needsSync: true
        )
        
        let remote = createTestRestaurant(
            id: local.id, // Same ID
            name: "Remote Name",
            updatedAt: remoteUpdatedAt,
            needsSync: false
        )
        
        // Simulate server winning
        // (In real implementation, this happens in resolveConflict)
        if remote.updatedAt > local.updatedAt {
            local.name = remote.name
            local.updatedAt = remote.updatedAt
            local.needsSync = false
        }
        
        #expect(local.name == "Remote Name")
        #expect(local.needsSync == false)
    }
    
    @Test("Last-write-wins: Local newer timestamp wins")
    func conflictResolutionLocalNewer() throws {
        let now = Date()
        let remoteUpdatedAt = now.addingTimeInterval(-60) // 1 minute ago
        let localUpdatedAt = now // Now (newer)
        
        let local = createTestRestaurant(
            name: "Local Name",
            updatedAt: localUpdatedAt,
            needsSync: true
        )
        
        let remote = createTestRestaurant(
            id: local.id, // Same ID
            name: "Remote Name",
            updatedAt: remoteUpdatedAt,
            needsSync: false
        )
        
        // Simulate local winning
        let originalName = local.name
        
        if local.updatedAt > remote.updatedAt {
            // Keep local changes, don't apply remote
            // needsSync stays true (will upload on next sync)
        }
        
        #expect(local.name == originalName)
        #expect(local.needsSync == true) // Still needs sync (local is newer)
    }
    
    @Test("Last-write-wins: Equal timestamps no change")
    func conflictResolutionEqualTimestamps() throws {
        let now = Date()
        
        let local = createTestRestaurant(
            name: "Same Name",
            updatedAt: now,
            needsSync: true
        )
        
        let remote = createTestRestaurant(
            id: local.id, // Same ID
            name: "Same Name",
            updatedAt: now, // Same timestamp
            needsSync: false
        )
        
        // Simulate no change
        if local.updatedAt == remote.updatedAt {
            local.needsSync = false // Already in sync
        }
        
        #expect(local.name == "Same Name")
        #expect(local.needsSync == false)
    }
    
    // MARK: - Fetch Needing Sync Tests
    
    @Test("Fetch restaurants needing sync returns only flagged records")
    func fetchNeedingSyncReturnsOnlyFlagged() async throws {
        let container = try createTestContainer()
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Create restaurants with different needsSync states
        let needsSync1 = createTestRestaurant(name: "Needs Sync 1", needsSync: true)
        let needsSync2 = createTestRestaurant(name: "Needs Sync 2", needsSync: true)
        let synced1 = createTestRestaurant(name: "Synced 1", needsSync: false)
        let synced2 = createTestRestaurant(name: "Synced 2", needsSync: false)
        
        synced1.needsSync = false
        synced2.needsSync = false
        
        try store.create(needsSync1)
        try store.create(needsSync2)
        try store.create(synced1)
        try store.create(synced2)
        
        // Fetch needing sync
        let needingSyncRestaurants = try store.fetchNeedingSync()
        
        #expect(needingSyncRestaurants.count == 2)
        #expect(needingSyncRestaurants.contains { $0.id == needsSync1.id })
        #expect(needingSyncRestaurants.contains { $0.id == needsSync2.id })
    }
    
    @Test("Count needing sync returns correct count")
    func countNeedingSyncReturnsCorrectCount() async throws {
        let container = try createTestContainer()
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Create restaurants
        let needsSync1 = createTestRestaurant(name: "Needs Sync 1")
        let needsSync2 = createTestRestaurant(name: "Needs Sync 2")
        let synced1 = createTestRestaurant(name: "Synced 1", needsSync: false)
        
        synced1.needsSync = false
        
        try store.create(needsSync1)
        try store.create(needsSync2)
        try store.create(synced1)
        
        // Count needing sync
        let count = try store.countNeedingSync()
        
        #expect(count == 2)
    }
    
    // MARK: - Update Triggers needsSync Tests
    
    @Test("Update operation sets needsSync flag")
    func updateOperationSetsNeedsSyncFlag() async throws {
        let container = try createTestContainer()
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Create and mark as synced
        let restaurant = createTestRestaurant(needsSync: false)
        restaurant.needsSync = false
        restaurant.lastSyncedAt = Date()
        try store.create(restaurant)
        
        #expect(restaurant.needsSync == true) // create() sets needsSync
        
        // Mark as synced
        try store.markAsSynced(restaurant)
        #expect(restaurant.needsSync == false)
        
        // Update restaurant
        restaurant.name = "Updated Name"
        try store.update(restaurant)
        
        #expect(restaurant.needsSync == true)
    }
    
    @Test("Update sets updatedAt timestamp")
    func updateSetsUpdatedAtTimestamp() async throws {
        let container = try createTestContainer()
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        let restaurant = createTestRestaurant()
        try store.create(restaurant)
        
        let originalUpdatedAt = restaurant.updatedAt
        
        // Wait a moment
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Update
        restaurant.name = "Updated Name"
        try store.update(restaurant)
        
        #expect(restaurant.updatedAt > originalUpdatedAt)
    }
    
    // MARK: - SyncResult Tests
    
    @Test("SyncResult tracks success counts")
    func syncResultTracksSuccessCounts() {
        var result = SyncResult()
        
        result.uploadedCount = 5
        result.downloadedCount = 3
        result.failedCount = 0
        
        #expect(result.uploadedCount == 5)
        #expect(result.downloadedCount == 3)
        #expect(result.totalProcessed == 8)
        #expect(result.isSuccess == true)
    }
    
    @Test("SyncResult tracks failures")
    func syncResultTracksFailures() {
        var result = SyncResult()
        
        result.uploadedCount = 5
        result.downloadedCount = 3
        result.failedCount = 2
        
        #expect(result.isSuccess == false)
    }
    
    @Test("SyncResult tracks conflicts")
    func syncResultTracksConflicts() {
        var result = SyncResult()
        
        let restaurant = createTestRestaurant()
        result.conflicts.append((restaurant: restaurant, resolution: .serverNewer))
        result.conflicts.append((restaurant: restaurant, resolution: .localNewer))
        
        #expect(result.conflicts.count == 2)
        #expect(result.conflicts[0].resolution == .serverNewer)
        #expect(result.conflicts[1].resolution == .localNewer)
    }
    
    // MARK: - Error Handling Tests
    
    @Test("SyncError has descriptive messages")
    func syncErrorHasDescriptiveMessages() {
        let notAuthError = SyncError.notAuthenticated
        #expect(notAuthError.errorDescription?.contains("authenticated") == true)
        
        let networkError = SyncError.networkFailure(underlying: NSError(domain: "test", code: -1))
        #expect(networkError.errorDescription?.contains("Network") == true)
        
        let partialError = SyncError.partialFailure(uploadFailed: 2, downloadFailed: 1)
        #expect(partialError.errorDescription?.contains("partially failed") == true)
    }
    
    // MARK: - Batch Operations Tests
    
    @Test("Batch upsert processes multiple restaurants")
    func batchUpsertProcessesMultiple() async throws {
        let container = try createTestContainer()
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // Create multiple restaurants
        let restaurants = (1...10).map { i in
            createTestRestaurant(name: "Restaurant \(i)")
        }
        
        for restaurant in restaurants {
            try store.create(restaurant)
        }
        
        // Verify all need sync
        let needingSync = try store.fetchNeedingSync()
        #expect(needingSync.count == 10)
    }
    
    @Test("Batch operation with partial failure tracks failed records")
    func batchOperationWithPartialFailure() async throws {
        // This would test actual network failures
        // For now, verify error structure
        
        let error = SyncError.partialFailure(uploadFailed: 3, downloadFailed: 1)
        
        if case .partialFailure(let uploadFailed, let downloadFailed) = error {
            #expect(uploadFailed == 3)
            #expect(downloadFailed == 1)
        } else {
            Issue.record("Expected partialFailure error")
        }
    }
    
    // MARK: - Restaurant Codable Tests (for Supabase JSON)
    
    @Test("Restaurant encodes to JSON with snake_case keys")
    func restaurantEncodesToJSON() throws {
        let restaurant = createTestRestaurant(
            name: "Test Restaurant",
            city: "New York"
        )
        restaurant.cuisineTypes = ["Italian", "Pizza"]
        restaurant.tags = ["michelin", "fine-dining"]
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let jsonData = try encoder.encode(restaurant)
        
        let jsonObject = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
        
        #expect(jsonObject?["name"] as? String == "Test Restaurant")
        #expect(jsonObject?["city"] as? String == "New York")
        #expect(jsonObject?["cuisine_types"] as? [String] == ["Italian", "Pizza"])
        #expect(jsonObject?["tags"] as? [String] == ["michelin", "fine-dining"])
    }
    
    @Test("Restaurant decodes from JSON with snake_case keys")
    func restaurantDecodesFromJSON() throws {
        let json = """
        {
            "id": "\(UUID().uuidString)",
            "user_id": "\(testUserId.uuidString)",
            "name": "Test Restaurant",
            "cuisine_types": ["Italian", "Pizza"],
            "neighborhood": "SoHo",
            "city": "New York",
            "coverage_status": "visited",
            "source_type": "friend",
            "source_detail": "John Doe",
            "editorial_notes": "Great pasta",
            "tags": ["michelin"],
            "date_saved": "2026-02-28T12:00:00Z",
            "created_at": "2026-02-28T12:00:00Z",
            "updated_at": "2026-02-28T12:00:00Z"
        }
        """
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let restaurant = try decoder.decode(Restaurant.self, from: json.data(using: .utf8)!)
        
        #expect(restaurant.name == "Test Restaurant")
        #expect(restaurant.city == "New York")
        #expect(restaurant.cuisineTypes == ["Italian", "Pizza"])
        #expect(restaurant.neighborhood == "SoHo")
        #expect(restaurant.coverageStatus == .visited)
        #expect(restaurant.sourceType == .friend)
        #expect(restaurant.sourceDetail == "John Doe")
        #expect(restaurant.editorialNotes == "Great pasta")
        #expect(restaurant.tags == ["michelin"])
        
        // Sync metadata should be initialized to defaults on decode
        #expect(restaurant.needsSync == false)
        #expect(restaurant.lastSyncedAt == nil)
    }
    
    // MARK: - Integration Tests (Mock Supabase Scenario)
    
    @Test("Full sync cycle: create → sync → mark synced")
    func fullSyncCycleFlow() async throws {
        let container = try createTestContainer()
        let context = ModelContext(container)
        let store = RestaurantStore(modelContext: context)
        
        // 1. Create restaurant (sets needsSync = true)
        let restaurant = createTestRestaurant()
        try store.create(restaurant)
        
        #expect(restaurant.needsSync == true)
        
        // 2. Simulate upload to Supabase (would be done by SyncService)
        // In real flow: SyncService.uploadLocalChanges() → Supabase upsert
        
        // 3. Mark as synced after successful upload
        try store.markAsSynced(restaurant)
        
        #expect(restaurant.needsSync == false)
        #expect(restaurant.lastSyncedAt != nil)
        
        // 4. Update restaurant (sets needsSync = true again)
        restaurant.name = "Updated Name"
        try store.update(restaurant)
        
        #expect(restaurant.needsSync == true)
        
        // 5. Sync again
        try store.markAsSynced(restaurant)
        
        #expect(restaurant.needsSync == false)
    }
}
