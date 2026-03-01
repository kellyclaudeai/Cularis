//
//  Restaurant.swift
//  Cularis
//
//  SwiftData model for restaurant records with Supabase sync support
//

import SwiftData
import Foundation

/// SwiftData model representing a restaurant in the professional knowledge base
@Model
final class Restaurant: Codable {
    // MARK: - Core Fields (Supabase Schema)
    
    @Attribute(.unique) var id: UUID
    var userId: UUID
    var name: String
    var cuisineTypes: [String]
    var neighborhood: String?
    var city: String
    var coverageStatus: CoverageStatus
    var sourceType: SourceType?
    var sourceDetail: String?
    var editorialNotes: String?
    var tags: [String]
    var dateSaved: Date
    var createdAt: Date
    var updatedAt: Date
    
    // MARK: - Sync Metadata
    
    var lastSyncedAt: Date?
    var needsSync: Bool
    
    // MARK: - Initialization
    
    init(
        id: UUID = UUID(),
        userId: UUID,
        name: String,
        cuisineTypes: [String] = [],
        neighborhood: String? = nil,
        city: String,
        coverageStatus: CoverageStatus = .wantToVisit,
        sourceType: SourceType? = nil,
        sourceDetail: String? = nil,
        editorialNotes: String? = nil,
        tags: [String] = [],
        dateSaved: Date = Date(),
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.cuisineTypes = cuisineTypes
        self.neighborhood = neighborhood
        self.city = city
        self.coverageStatus = coverageStatus
        self.sourceType = sourceType
        self.sourceDetail = sourceDetail
        self.editorialNotes = editorialNotes
        self.tags = tags
        self.dateSaved = dateSaved
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = nil
        self.needsSync = true
    }
    
    // MARK: - Computed Properties
    
    /// Human-readable source attribution for display
    var displaySourceAttribution: String {
        guard let sourceType = sourceType else {
            return "Unknown source"
        }
        
        let baseAttribution: String
        switch sourceType {
        case .friend:
            baseAttribution = "Recommended by friend"
        case .newsletter:
            baseAttribution = "From newsletter"
        case .instagram:
            baseAttribution = "Found on Instagram"
        case .tiktok:
            baseAttribution = "Found on TikTok"
        case .pressTrip:
            baseAttribution = "Press trip"
        case .other:
            baseAttribution = "Other source"
        }
        
        if let detail = sourceDetail, !detail.isEmpty {
            return "\(baseAttribution): \(detail)"
        }
        
        return baseAttribution
    }
    
    /// Formatted date saved for display (e.g., "Feb 28, 2026")
    var formattedDateSaved: String {
        dateSaved.formatted(date: .abbreviated, time: .omitted)
    }
    
    // MARK: - Codable Implementation (for Supabase JSON sync)
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case cuisineTypes = "cuisine_types"
        case neighborhood
        case city
        case coverageStatus = "coverage_status"
        case sourceType = "source_type"
        case sourceDetail = "source_detail"
        case editorialNotes = "editorial_notes"
        case tags
        case dateSaved = "date_saved"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(UUID.self, forKey: .id)
        userId = try container.decode(UUID.self, forKey: .userId)
        name = try container.decode(String.self, forKey: .name)
        cuisineTypes = try container.decodeIfPresent([String].self, forKey: .cuisineTypes) ?? []
        neighborhood = try container.decodeIfPresent(String.self, forKey: .neighborhood)
        city = try container.decode(String.self, forKey: .city)
        coverageStatus = try container.decode(CoverageStatus.self, forKey: .coverageStatus)
        sourceType = try container.decodeIfPresent(SourceType.self, forKey: .sourceType)
        sourceDetail = try container.decodeIfPresent(String.self, forKey: .sourceDetail)
        editorialNotes = try container.decodeIfPresent(String.self, forKey: .editorialNotes)
        tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
        dateSaved = try container.decode(Date.self, forKey: .dateSaved)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        
        // Sync metadata not decoded from Supabase (local only)
        lastSyncedAt = nil
        needsSync = false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(userId, forKey: .userId)
        try container.encode(name, forKey: .name)
        try container.encode(cuisineTypes, forKey: .cuisineTypes)
        try container.encodeIfPresent(neighborhood, forKey: .neighborhood)
        try container.encode(city, forKey: .city)
        try container.encode(coverageStatus, forKey: .coverageStatus)
        try container.encodeIfPresent(sourceType, forKey: .sourceType)
        try container.encodeIfPresent(sourceDetail, forKey: .sourceDetail)
        try container.encodeIfPresent(editorialNotes, forKey: .editorialNotes)
        try container.encode(tags, forKey: .tags)
        try container.encode(dateSaved, forKey: .dateSaved)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        
        // Sync metadata not encoded to Supabase (local only)
    }
}

// MARK: - Coverage Status Enum

/// Restaurant coverage workflow stage matching Supabase CHECK constraint
enum CoverageStatus: String, Codable, CaseIterable {
    case wantToVisit = "want-to-visit"
    case visited = "visited"
    case reviewed = "reviewed"
    case published = "published"
    
    var displayName: String {
        switch self {
        case .wantToVisit:
            return "Want to Visit"
        case .visited:
            return "Visited"
        case .reviewed:
            return "Reviewed"
        case .published:
            return "Published"
        }
    }
}

// MARK: - Source Type Enum

/// Attribution source for restaurant recommendation matching Supabase CHECK constraint
enum SourceType: String, Codable, CaseIterable {
    case friend = "friend"
    case newsletter = "newsletter"
    case instagram = "instagram"
    case tiktok = "tiktok"
    case pressTrip = "press-trip"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .friend:
            return "Friend"
        case .newsletter:
            return "Newsletter"
        case .instagram:
            return "Instagram"
        case .tiktok:
            return "TikTok"
        case .pressTrip:
            return "Press Trip"
        case .other:
            return "Other"
        }
    }
    
    var iconName: String {
        switch self {
        case .friend:
            return "person.fill"
        case .newsletter:
            return "envelope.fill"
        case .instagram:
            return "camera.fill"
        case .tiktok:
            return "music.note"
        case .pressTrip:
            return "airplane"
        case .other:
            return "questionmark.circle.fill"
        }
    }
}
