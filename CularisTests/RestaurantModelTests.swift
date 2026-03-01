//
//  RestaurantModelTests.swift
//  CularisTests
//
//  Unit tests for Restaurant SwiftData model
//

import Testing
import Foundation
@testable import Cularis

@Suite("Restaurant Model Tests")
struct RestaurantModelTests {
    
    // MARK: - Model Creation Tests
    
    @Test("Create restaurant with required fields only")
    func createMinimalRestaurant() throws {
        let userId = UUID()
        let restaurant = Restaurant(
            userId: userId,
            name: "Le Bernardin",
            city: "New York"
        )
        
        #expect(restaurant.id != UUID())
        #expect(restaurant.userId == userId)
        #expect(restaurant.name == "Le Bernardin")
        #expect(restaurant.city == "New York")
        #expect(restaurant.coverageStatus == .wantToVisit)
        #expect(restaurant.cuisineTypes.isEmpty)
        #expect(restaurant.tags.isEmpty)
        #expect(restaurant.needsSync == true)
        #expect(restaurant.lastSyncedAt == nil)
    }
    
    @Test("Create restaurant with all fields populated")
    func createFullRestaurant() throws {
        let userId = UUID()
        let id = UUID()
        let dateSaved = Date()
        let createdAt = Date()
        let updatedAt = Date()
        
        let restaurant = Restaurant(
            id: id,
            userId: userId,
            name: "Alinea",
            cuisineTypes: ["Modern American", "Molecular Gastronomy"],
            neighborhood: "Lincoln Park",
            city: "Chicago",
            coverageStatus: .reviewed,
            sourceType: .pressTrip,
            sourceDetail: "Michelin Guide press event",
            editorialNotes: "Three Michelin stars. Innovative tasting menu with theatrical presentation.",
            tags: ["michelin", "fine-dining", "tasting-menu"],
            dateSaved: dateSaved,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
        
        #expect(restaurant.id == id)
        #expect(restaurant.userId == userId)
        #expect(restaurant.name == "Alinea")
        #expect(restaurant.cuisineTypes.count == 2)
        #expect(restaurant.cuisineTypes.contains("Modern American"))
        #expect(restaurant.neighborhood == "Lincoln Park")
        #expect(restaurant.city == "Chicago")
        #expect(restaurant.coverageStatus == .reviewed)
        #expect(restaurant.sourceType == .pressTrip)
        #expect(restaurant.sourceDetail == "Michelin Guide press event")
        #expect(restaurant.editorialNotes?.contains("Three Michelin stars") == true)
        #expect(restaurant.tags.count == 3)
        #expect(restaurant.dateSaved == dateSaved)
        #expect(restaurant.createdAt == createdAt)
        #expect(restaurant.updatedAt == updatedAt)
        #expect(restaurant.needsSync == true)
    }
    
    @Test("Default values are set correctly")
    func defaultValues() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "Test City"
        )
        
        #expect(restaurant.coverageStatus == .wantToVisit)
        #expect(restaurant.cuisineTypes == [])
        #expect(restaurant.tags == [])
        #expect(restaurant.needsSync == true)
        #expect(restaurant.lastSyncedAt == nil)
        #expect(restaurant.sourceType == nil)
        #expect(restaurant.sourceDetail == nil)
        #expect(restaurant.editorialNotes == nil)
        #expect(restaurant.neighborhood == nil)
    }
    
    // MARK: - Computed Properties Tests
    
    @Test("Display source attribution with source type only")
    func sourceAttributionWithoutDetail() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test",
            city: "Test",
            sourceType: .friend
        )
        
        #expect(restaurant.displaySourceAttribution == "Recommended by friend")
    }
    
    @Test("Display source attribution with source detail")
    func sourceAttributionWithDetail() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test",
            city: "Test",
            sourceType: .newsletter,
            sourceDetail: "Eater Newsletter"
        )
        
        #expect(restaurant.displaySourceAttribution == "From newsletter: Eater Newsletter")
    }
    
    @Test("Display source attribution for all source types")
    func allSourceTypeAttributions() throws {
        let testCases: [(SourceType, String)] = [
            (.friend, "Recommended by friend"),
            (.newsletter, "From newsletter"),
            (.instagram, "Found on Instagram"),
            (.tiktok, "Found on TikTok"),
            (.pressTrip, "Press trip"),
            (.other, "Other source")
        ]
        
        for (sourceType, expectedPrefix) in testCases {
            let restaurant = Restaurant(
                userId: UUID(),
                name: "Test",
                city: "Test",
                sourceType: sourceType
            )
            #expect(restaurant.displaySourceAttribution == expectedPrefix)
        }
    }
    
    @Test("Display source attribution with no source type")
    func sourceAttributionNone() throws {
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test",
            city: "Test"
        )
        
        #expect(restaurant.displaySourceAttribution == "Unknown source")
    }
    
    @Test("Formatted date saved")
    func formattedDate() throws {
        let calendar = Calendar.current
        let date = calendar.date(from: DateComponents(year: 2026, month: 2, day: 28))!
        
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test",
            city: "Test",
            dateSaved: date
        )
        
        // Format should be "Feb 28, 2026" (abbreviated date, no time)
        let formatted = restaurant.formattedDateSaved
        #expect(formatted.contains("Feb") || formatted.contains("2"))
        #expect(formatted.contains("2026"))
    }
    
    // MARK: - Codable Tests (JSON Serialization for Supabase)
    
    @Test("Encode restaurant to JSON")
    func encodeToJSON() throws {
        let userId = UUID(uuidString: "12345678-1234-1234-1234-123456789012")!
        let id = UUID(uuidString: "87654321-4321-4321-4321-210987654321")!
        
        let restaurant = Restaurant(
            id: id,
            userId: userId,
            name: "Test Restaurant",
            cuisineTypes: ["Italian", "Seafood"],
            neighborhood: "West Loop",
            city: "Chicago",
            coverageStatus: .visited,
            sourceType: .instagram,
            sourceDetail: "@foodie_chi",
            editorialNotes: "Great pasta!",
            tags: ["casual", "pasta"],
            dateSaved: Date(timeIntervalSince1970: 1709164800), // Fixed date for testing
            createdAt: Date(timeIntervalSince1970: 1709164800),
            updatedAt: Date(timeIntervalSince1970: 1709164800)
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let jsonData = try encoder.encode(restaurant)
        let json = try JSONSerialization.jsonObject(with: jsonData) as! [String: Any]
        
        // Verify all fields are encoded with correct keys (snake_case for Supabase)
        #expect(json["id"] as? String == id.uuidString.lowercased())
        #expect(json["user_id"] as? String == userId.uuidString.lowercased())
        #expect(json["name"] as? String == "Test Restaurant")
        #expect((json["cuisine_types"] as? [String])?.count == 2)
        #expect(json["neighborhood"] as? String == "West Loop")
        #expect(json["city"] as? String == "Chicago")
        #expect(json["coverage_status"] as? String == "visited")
        #expect(json["source_type"] as? String == "instagram")
        #expect(json["source_detail"] as? String == "@foodie_chi")
        #expect(json["editorial_notes"] as? String == "Great pasta!")
        #expect((json["tags"] as? [String])?.count == 2)
        
        // Sync metadata should NOT be encoded
        #expect(json["needs_sync"] == nil)
        #expect(json["last_synced_at"] == nil)
    }
    
    @Test("Decode restaurant from JSON")
    func decodeFromJSON() throws {
        let json = """
        {
            "id": "87654321-4321-4321-4321-210987654321",
            "user_id": "12345678-1234-1234-1234-123456789012",
            "name": "Decoded Restaurant",
            "cuisine_types": ["French", "Modern"],
            "neighborhood": "River North",
            "city": "Chicago",
            "coverage_status": "reviewed",
            "source_type": "newsletter",
            "source_detail": "Eater Chicago",
            "editorial_notes": "Excellent wine list",
            "tags": ["wine", "romantic"],
            "date_saved": "2026-02-28T12:00:00Z",
            "created_at": "2026-02-28T12:00:00Z",
            "updated_at": "2026-02-28T12:00:00Z"
        }
        """
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let restaurant = try decoder.decode(Restaurant.self, from: json.data(using: .utf8)!)
        
        #expect(restaurant.id.uuidString.lowercased() == "87654321-4321-4321-4321-210987654321")
        #expect(restaurant.userId.uuidString.lowercased() == "12345678-1234-1234-1234-123456789012")
        #expect(restaurant.name == "Decoded Restaurant")
        #expect(restaurant.cuisineTypes == ["French", "Modern"])
        #expect(restaurant.neighborhood == "River North")
        #expect(restaurant.city == "Chicago")
        #expect(restaurant.coverageStatus == .reviewed)
        #expect(restaurant.sourceType == .newsletter)
        #expect(restaurant.sourceDetail == "Eater Chicago")
        #expect(restaurant.editorialNotes == "Excellent wine list")
        #expect(restaurant.tags == ["wine", "romantic"])
        
        // Sync metadata should be initialized with default values after decode
        #expect(restaurant.needsSync == false) // Decoded from server = already synced
        #expect(restaurant.lastSyncedAt == nil)
    }
    
    @Test("Decode restaurant with missing optional fields")
    func decodeMinimalJSON() throws {
        let json = """
        {
            "id": "87654321-4321-4321-4321-210987654321",
            "user_id": "12345678-1234-1234-1234-123456789012",
            "name": "Minimal Restaurant",
            "city": "New York",
            "coverage_status": "want-to-visit",
            "date_saved": "2026-02-28T12:00:00Z",
            "created_at": "2026-02-28T12:00:00Z",
            "updated_at": "2026-02-28T12:00:00Z"
        }
        """
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let restaurant = try decoder.decode(Restaurant.self, from: json.data(using: .utf8)!)
        
        #expect(restaurant.name == "Minimal Restaurant")
        #expect(restaurant.city == "New York")
        #expect(restaurant.cuisineTypes == []) // Default empty array
        #expect(restaurant.tags == []) // Default empty array
        #expect(restaurant.neighborhood == nil)
        #expect(restaurant.sourceType == nil)
        #expect(restaurant.sourceDetail == nil)
        #expect(restaurant.editorialNotes == nil)
    }
    
    @Test("Round-trip encoding and decoding")
    func roundTripCodable() throws {
        let original = Restaurant(
            userId: UUID(),
            name: "Round Trip Test",
            cuisineTypes: ["Japanese", "Sushi"],
            neighborhood: "Wicker Park",
            city: "Chicago",
            coverageStatus: .published,
            sourceType: .friend,
            sourceDetail: "Sarah K.",
            editorialNotes: "Best omakase in the city",
            tags: ["omakase", "expensive", "reservations-required"]
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let jsonData = try encoder.encode(original)
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(Restaurant.self, from: jsonData)
        
        #expect(decoded.id == original.id)
        #expect(decoded.userId == original.userId)
        #expect(decoded.name == original.name)
        #expect(decoded.cuisineTypes == original.cuisineTypes)
        #expect(decoded.neighborhood == original.neighborhood)
        #expect(decoded.city == original.city)
        #expect(decoded.coverageStatus == original.coverageStatus)
        #expect(decoded.sourceType == original.sourceType)
        #expect(decoded.sourceDetail == original.sourceDetail)
        #expect(decoded.editorialNotes == original.editorialNotes)
        #expect(decoded.tags == original.tags)
    }
    
    // MARK: - Enum Tests
    
    @Test("Coverage status enum cases")
    func coverageStatusCases() throws {
        #expect(CoverageStatus.allCases.count == 4)
        #expect(CoverageStatus.allCases.contains(.wantToVisit))
        #expect(CoverageStatus.allCases.contains(.visited))
        #expect(CoverageStatus.allCases.contains(.reviewed))
        #expect(CoverageStatus.allCases.contains(.published))
    }
    
    @Test("Coverage status raw values match Supabase schema")
    func coverageStatusRawValues() throws {
        #expect(CoverageStatus.wantToVisit.rawValue == "want-to-visit")
        #expect(CoverageStatus.visited.rawValue == "visited")
        #expect(CoverageStatus.reviewed.rawValue == "reviewed")
        #expect(CoverageStatus.published.rawValue == "published")
    }
    
    @Test("Coverage status display names")
    func coverageStatusDisplayNames() throws {
        #expect(CoverageStatus.wantToVisit.displayName == "Want to Visit")
        #expect(CoverageStatus.visited.displayName == "Visited")
        #expect(CoverageStatus.reviewed.displayName == "Reviewed")
        #expect(CoverageStatus.published.displayName == "Published")
    }
    
    @Test("Source type enum cases")
    func sourceTypeCases() throws {
        #expect(SourceType.allCases.count == 6)
        #expect(SourceType.allCases.contains(.friend))
        #expect(SourceType.allCases.contains(.newsletter))
        #expect(SourceType.allCases.contains(.instagram))
        #expect(SourceType.allCases.contains(.tiktok))
        #expect(SourceType.allCases.contains(.pressTrip))
        #expect(SourceType.allCases.contains(.other))
    }
    
    @Test("Source type raw values match Supabase schema")
    func sourceTypeRawValues() throws {
        #expect(SourceType.friend.rawValue == "friend")
        #expect(SourceType.newsletter.rawValue == "newsletter")
        #expect(SourceType.instagram.rawValue == "instagram")
        #expect(SourceType.tiktok.rawValue == "tiktok")
        #expect(SourceType.pressTrip.rawValue == "press-trip")
        #expect(SourceType.other.rawValue == "other")
    }
    
    @Test("Source type display names")
    func sourceTypeDisplayNames() throws {
        #expect(SourceType.friend.displayName == "Friend")
        #expect(SourceType.newsletter.displayName == "Newsletter")
        #expect(SourceType.instagram.displayName == "Instagram")
        #expect(SourceType.tiktok.displayName == "TikTok")
        #expect(SourceType.pressTrip.displayName == "Press Trip")
        #expect(SourceType.other.displayName == "Other")
    }
    
    @Test("Source type icon names for SF Symbols")
    func sourceTypeIcons() throws {
        #expect(SourceType.friend.iconName == "person.fill")
        #expect(SourceType.newsletter.iconName == "envelope.fill")
        #expect(SourceType.instagram.iconName == "camera.fill")
        #expect(SourceType.tiktok.iconName == "music.note")
        #expect(SourceType.pressTrip.iconName == "airplane")
        #expect(SourceType.other.iconName == "ellipsis.circle.fill")
    }
}
