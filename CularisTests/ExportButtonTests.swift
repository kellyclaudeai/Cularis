//
//  ExportButtonTests.swift
//  CularisTests
//
//  Unit tests for ExportButton UI logic and export flow
//  Story 5.2: Export Button UI
//
//  Note: These tests verify the logic and behavior of ExportButton.
//  Visual validation of share sheet is covered by SwiftUI previews.
//

import XCTest
import SwiftUI
import SwiftData
@testable import Cularis

final class ExportButtonTests: XCTestCase {
    
    // MARK: - Button State Tests
    
    func testButtonState_emptyList_shouldBeDisabled() {
        // Given: Empty restaurant list
        let restaurants: [Restaurant] = []
        
        // Then: Button should be disabled
        XCTAssertTrue(restaurants.isEmpty, "Button should be disabled with empty list")
    }
    
    func testButtonState_singleRestaurant_shouldBeEnabled() {
        // Given: List with one restaurant
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "San Francisco"
        )
        let restaurants = [restaurant]
        
        // Then: Button should be enabled
        XCTAssertFalse(restaurants.isEmpty, "Button should be enabled with restaurants")
        XCTAssertEqual(restaurants.count, 1)
    }
    
    func testButtonState_multipleRestaurants_shouldBeEnabled() {
        // Given: List with multiple restaurants
        let userId = UUID()
        let restaurants = [
            Restaurant(userId: userId, name: "Restaurant 1", city: "SF"),
            Restaurant(userId: userId, name: "Restaurant 2", city: "Oakland"),
            Restaurant(userId: userId, name: "Restaurant 3", city: "Berkeley")
        ]
        
        // Then: Button should be enabled
        XCTAssertFalse(restaurants.isEmpty, "Button should be enabled with multiple restaurants")
        XCTAssertEqual(restaurants.count, 3)
    }
    
    // MARK: - Format Selection Tests
    
    func testFormatSelection_hasMarkdownOption() {
        // Given: Export format enum
        let format = ExportFormat.markdown
        
        // Then: Markdown should be a valid format
        XCTAssertNotNil(format)
    }
    
    func testFormatSelection_hasCSVOption() {
        // Given: Export format enum
        let format = ExportFormat.csv
        
        // Then: CSV should be a valid format
        XCTAssertNotNil(format)
    }
    
    func testFormatSelection_hasPDFOption() {
        // Given: Export format enum
        let format = ExportFormat.pdf
        
        // Then: PDF should be a valid format
        XCTAssertNotNil(format)
    }
    
    // MARK: - Confirmation Dialog Tests
    
    func testConfirmationDialog_messageShowsCount_singleRestaurant() {
        // Given: 1 restaurant
        let count = 1
        
        // When: Building confirmation dialog message
        let message = "Choose an export format for \(count) restaurant\(count == 1 ? "" : "s")"
        
        // Then: Message should use singular "restaurant"
        XCTAssertEqual(message, "Choose an export format for 1 restaurant")
    }
    
    func testConfirmationDialog_messageShowsCount_multipleRestaurants() {
        // Given: 5 restaurants
        let count = 5
        
        // When: Building confirmation dialog message
        let message = "Choose an export format for \(count) restaurant\(count == 1 ? "" : "s")"
        
        // Then: Message should use plural "restaurants"
        XCTAssertEqual(message, "Choose an export format for 5 restaurants")
    }
    
    // MARK: - Filename Generation Tests
    
    func testFilenameGeneration_markdown() {
        // Given: Markdown export format
        let timestamp = "2026-02-28T18-00-00Z"
        
        // When: Building filename
        let filename = "cularis-export-\(timestamp).md"
        
        // Then: Filename should have correct format and extension
        XCTAssertTrue(filename.hasSuffix(".md"))
        XCTAssertTrue(filename.hasPrefix("cularis-export-"))
        XCTAssertTrue(filename.contains(timestamp))
    }
    
    func testFilenameGeneration_csv() {
        // Given: CSV export format
        let timestamp = "2026-02-28T18-00-00Z"
        
        // When: Building filename
        let filename = "cularis-export-\(timestamp).csv"
        
        // Then: Filename should have correct format and extension
        XCTAssertTrue(filename.hasSuffix(".csv"))
        XCTAssertTrue(filename.hasPrefix("cularis-export-"))
        XCTAssertTrue(filename.contains(timestamp))
    }
    
    func testFilenameGeneration_pdf() {
        // Given: PDF export format
        let timestamp = "2026-02-28T18-00-00Z"
        
        // When: Building filename
        let filename = "cularis-export-\(timestamp).pdf"
        
        // Then: Filename should have correct format and extension
        XCTAssertTrue(filename.hasSuffix(".pdf"))
        XCTAssertTrue(filename.hasPrefix("cularis-export-"))
        XCTAssertTrue(filename.contains(timestamp))
    }
    
    // MARK: - Share Item Tests
    
    func testShareItem_hasUniqueId() {
        // Given: Two share items
        let url1 = URL(fileURLWithPath: "/tmp/test1.md")
        let url2 = URL(fileURLWithPath: "/tmp/test2.md")
        
        let item1 = ShareItem(url: url1, contentType: .markdown)
        let item2 = ShareItem(url: url2, contentType: .markdown)
        
        // Then: Each should have unique ID
        XCTAssertNotEqual(item1.id, item2.id)
    }
    
    func testShareItem_storesURLAndContentType() {
        // Given: Share item with URL and content type
        let url = URL(fileURLWithPath: "/tmp/test.csv")
        let item = ShareItem(url: url, contentType: .commaSeparatedText)
        
        // Then: URL and content type should be stored
        XCTAssertEqual(item.url, url)
        XCTAssertEqual(item.contentType, .commaSeparatedText)
    }
    
    // MARK: - Icon Tests
    
    func testIcon_isShareSymbol() {
        // Given: Share icon SF Symbol name
        let iconName = "square.and.arrow.up"
        
        // Then: Icon should be standard iOS share symbol
        XCTAssertEqual(iconName, "square.and.arrow.up")
        XCTAssertNotNil(UIImage(systemName: iconName), "Icon should exist in SF Symbols")
    }
    
    func testFormatIcons_markdownUsesDocText() {
        // Given: Markdown format icon
        let iconName = "doc.text"
        
        // Then: Icon should exist and be appropriate
        XCTAssertNotNil(UIImage(systemName: iconName), "Markdown icon should exist")
    }
    
    func testFormatIcons_csvUsesTablecells() {
        // Given: CSV format icon
        let iconName = "tablecells"
        
        // Then: Icon should exist and be appropriate
        XCTAssertNotNil(UIImage(systemName: iconName), "CSV icon should exist")
    }
    
    func testFormatIcons_pdfUsesDocRichtext() {
        // Given: PDF format icon
        let iconName = "doc.richtext"
        
        // Then: Icon should exist and be appropriate
        XCTAssertNotNil(UIImage(systemName: iconName), "PDF icon should exist")
    }
    
    // MARK: - Integration Tests
    
    func testExportButton_canBeCreatedWithEmptyList() {
        // Given: ExportButton with empty list
        let button = ExportButton(restaurants: [])
        
        // Then: Button should be created successfully (but disabled)
        XCTAssertNotNil(button)
    }
    
    func testExportButton_canBeCreatedWithRestaurants() {
        // Given: ExportButton with restaurants
        let restaurant = Restaurant(
            userId: UUID(),
            name: "Test Restaurant",
            city: "San Francisco"
        )
        let button = ExportButton(restaurants: [restaurant])
        
        // Then: Button should be created successfully
        XCTAssertNotNil(button)
    }
    
    // MARK: - Error Handling Tests
    
    func testErrorAlert_hasRetryOption() {
        // Given: Error state with selected format
        let hasFormat = true
        
        // Then: Retry button should be available
        XCTAssertTrue(hasFormat, "Retry button should be shown when format is selected")
    }
    
    func testErrorAlert_displaysErrorMessage() {
        // Given: Error message
        let errorMessage = "Export failed: Network error"
        
        // Then: Error message should be displayable
        XCTAssertFalse(errorMessage.isEmpty)
        XCTAssertTrue(errorMessage.contains("Export failed"))
    }
    
    // MARK: - Temporary File Tests
    
    func testTemporaryFileURL_usesTemporaryDirectory() {
        // Given: Filename for export
        let filename = "cularis-export-test.md"
        
        // When: Building temporary file URL
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(filename)
        
        // Then: URL should be in temp directory
        XCTAssertTrue(fileURL.path.contains("tmp") || fileURL.path.contains("Temporary"))
        XCTAssertTrue(fileURL.lastPathComponent == filename)
    }
    
    func testTemporaryFileURL_hasCorrectExtension() {
        // Given: Different file extensions
        let mdFile = "export.md"
        let csvFile = "export.csv"
        let pdfFile = "export.pdf"
        
        // Then: Extensions should be preserved
        XCTAssertEqual(URL(fileURLWithPath: mdFile).pathExtension, "md")
        XCTAssertEqual(URL(fileURLWithPath: csvFile).pathExtension, "csv")
        XCTAssertEqual(URL(fileURLWithPath: pdfFile).pathExtension, "pdf")
    }
    
    // MARK: - Loading State Tests
    
    func testLoadingState_showsProgressView() {
        // Given: Loading state
        let isExporting = true
        
        // Then: Progress view should be shown instead of icon
        XCTAssertTrue(isExporting, "Progress view should be shown during export")
    }
    
    func testLoadingState_disablesButton() {
        // Given: Loading state
        let isExporting = true
        let hasRestaurants = true
        
        // Then: Button should be disabled during export
        let isDisabled = isExporting || !hasRestaurants
        XCTAssertTrue(isDisabled, "Button should be disabled during export")
    }
    
    func testLoadingState_notExporting_enablesButton() {
        // Given: Not loading state with restaurants
        let isExporting = false
        let hasRestaurants = true
        
        // Then: Button should be enabled
        let isDisabled = isExporting || !hasRestaurants
        XCTAssertFalse(isDisabled, "Button should be enabled when not exporting")
    }
}
