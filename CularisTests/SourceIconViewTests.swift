//
//  SourceIconViewTests.swift
//  CularisTests
//
//  Unit tests for SourceIconView component
//

import XCTest
import SwiftUI
@testable import Cularis

/// Tests for SourceIconView component
final class SourceIconViewTests: XCTestCase {
    
    // MARK: - Icon Mapping Tests
    
    /// Test that each SourceType maps to the correct SF Symbol
    func testIconMapping() {
        // Given: All source types with their expected SF Symbol names
        let expectedMappings: [(SourceType, String)] = [
            (.friend, "person.fill"),
            (.newsletter, "envelope.fill"),
            (.instagram, "camera.fill"),
            (.tiktok, "music.note"),
            (.pressTrip, "airplane"),
            (.other, "questionmark.circle.fill")
        ]
        
        // When/Then: Verify each source type maps to the correct icon
        for (sourceType, expectedIcon) in expectedMappings {
            XCTAssertEqual(
                sourceType.iconName,
                expectedIcon,
                "SourceType.\(sourceType.rawValue) should map to '\(expectedIcon)'"
            )
        }
    }
    
    /// Test that all SourceType cases are covered in icon mapping
    func testAllSourceTypesCovered() {
        // Given: All source type cases
        let allCases = SourceType.allCases
        
        // When: Get icon names for all cases
        let iconNames = allCases.map { $0.iconName }
        
        // Then: Every case should have a non-empty icon name
        XCTAssertEqual(
            iconNames.count,
            allCases.count,
            "All source types should have icon mappings"
        )
        
        for iconName in iconNames {
            XCTAssertFalse(
                iconName.isEmpty,
                "Icon name should not be empty"
            )
        }
    }
    
    /// Test that icon names are valid SF Symbol identifiers
    func testIconNamesAreValidSFSymbols() {
        // Given: All source types
        let allCases = SourceType.allCases
        
        // When/Then: Each icon name should be a valid SF Symbol
        for sourceType in allCases {
            let iconName = sourceType.iconName
            let image = UIImage(systemName: iconName)
            
            XCTAssertNotNil(
                image,
                "'\(iconName)' should be a valid SF Symbol for SourceType.\(sourceType.rawValue)"
            )
        }
    }
    
    // MARK: - Component Tests
    
    /// Test SourceIconView initializes with correct source type
    func testSourceIconViewInitialization() {
        // Given: Different source types
        let sourceTypes = SourceType.allCases
        
        // When/Then: Each source type should initialize correctly
        for sourceType in sourceTypes {
            let iconView = SourceIconView(sourceType: sourceType)
            XCTAssertEqual(
                iconView.sourceType,
                sourceType,
                "SourceIconView should store the correct source type"
            )
        }
    }
    
    /// Test SourceIconView default size
    func testSourceIconViewDefaultSize() {
        // Given: A source icon view with default size
        let iconView = SourceIconView(sourceType: .friend)
        
        // When/Then: Default size should be 16
        XCTAssertEqual(
            iconView.size,
            16,
            "Default icon size should be 16 points"
        )
    }
    
    /// Test SourceIconView custom size
    func testSourceIconViewCustomSize() {
        // Given: Custom sizes
        let customSizes: [CGFloat] = [12, 16, 20, 24, 32]
        
        // When/Then: Each custom size should be preserved
        for size in customSizes {
            let iconView = SourceIconView(sourceType: .friend, size: size)
            XCTAssertEqual(
                iconView.size,
                size,
                "Custom icon size should be \(size) points"
            )
        }
    }
    
    // MARK: - Display Name Tests
    
    /// Test that each SourceType has a human-readable display name
    func testDisplayNames() {
        // Given: All source types with expected display names
        let expectedDisplayNames: [(SourceType, String)] = [
            (.friend, "Friend"),
            (.newsletter, "Newsletter"),
            (.instagram, "Instagram"),
            (.tiktok, "TikTok"),
            (.pressTrip, "Press Trip"),
            (.other, "Other")
        ]
        
        // When/Then: Verify each source type has the correct display name
        for (sourceType, expectedName) in expectedDisplayNames {
            XCTAssertEqual(
                sourceType.displayName,
                expectedName,
                "SourceType.\(sourceType.rawValue) should have display name '\(expectedName)'"
            )
        }
    }
    
    // MARK: - Integration Tests
    
    /// Test that SourceIconView can be rendered for all source types without crashing
    func testRenderingAllSourceTypes() {
        // Given: All source types
        let allCases = SourceType.allCases
        
        // When/Then: Each source type should render without errors
        for sourceType in allCases {
            // This creates the view; in a real UI test, we'd verify rendering
            // For unit tests, we verify it doesn't crash
            let iconView = SourceIconView(sourceType: sourceType)
            XCTAssertNotNil(
                iconView.body,
                "SourceIconView should render for \(sourceType.rawValue)"
            )
        }
    }
    
    /// Test icon uniqueness across source types
    func testIconUniqueness() {
        // Given: All source types
        let allCases = SourceType.allCases
        let iconNames = allCases.map { $0.iconName }
        
        // When: Count unique icon names
        let uniqueIconNames = Set(iconNames)
        
        // Then: All icons should be unique (each source type has distinct icon)
        XCTAssertEqual(
            uniqueIconNames.count,
            allCases.count,
            "Each source type should have a unique icon"
        )
    }
}
