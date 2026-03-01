//
//  ExportServiceTests.swift
//  CularisTests
//
//  Unit tests for ExportService (Markdown, CSV, PDF)
//

import Testing
import Foundation
import UIKit
@testable import Cularis

@Suite("ExportService Tests")
struct ExportServiceTests {
    
    // MARK: - Test Data
    
    /// Create a complete test restaurant with all fields populated
    private func createCompleteRestaurant() -> Restaurant {
        Restaurant(
            id: UUID(),
            userId: UUID(),
            name: "Le Bernardin",
            cuisineTypes: ["French", "Seafood"],
            neighborhood: "Midtown",
            city: "New York",
            coverageStatus: .reviewed,
            sourceType: .newsletter,
            sourceDetail: "Eater NY Weekly",
            editorialNotes: "Three Michelin stars. Eric Ripert's legendary seafood temple. Known for impeccable technique and the finest fish in NYC.",
            tags: ["michelin", "fine-dining", "special-occasion"],
            dateSaved: Date(timeIntervalSince1970: 1709164800), // Feb 28, 2024
            createdAt: Date(timeIntervalSince1970: 1709164800),
            updatedAt: Date(timeIntervalSince1970: 1709164800)
        )
    }
    
    /// Create a minimal test restaurant with only required fields
    private func createMinimalRestaurant() -> Restaurant {
        Restaurant(
            id: UUID(),
            userId: UUID(),
            name: "Corner Pizza",
            city: "Brooklyn"
        )
    }
    
    /// Create a restaurant with special characters for CSV escaping tests
    private func createSpecialCharacterRestaurant() -> Restaurant {
        Restaurant(
            id: UUID(),
            userId: UUID(),
            name: "Le Bistro, \"The Best\"",
            cuisineTypes: ["French", "New, American"],
            neighborhood: "West Village",
            city: "New York",
            editorialNotes: "She said \"amazing\" food.\nGreat service, too!",
            tags: ["quote-test", "comma,test"]
        )
    }
    
    // MARK: - Markdown Export Tests
    
    @Test("Markdown export - complete restaurant")
    func testMarkdownExportComplete() async throws {
        let service = ExportService.shared
        let restaurant = createCompleteRestaurant()
        
        let markdown = try await service.exportMarkdown([restaurant])
        
        // Check header
        #expect(markdown.contains("# Cularis Restaurant Export"))
        #expect(markdown.contains("**Total Records:** 1"))
        
        // Check restaurant name as H2
        #expect(markdown.contains("## Le Bernardin"))
        
        // Check location
        #expect(markdown.contains("**Location:** Midtown, New York"))
        
        // Check cuisine
        #expect(markdown.contains("**Cuisine:** French, Seafood"))
        
        // Check status
        #expect(markdown.contains("**Status:** Reviewed"))
        
        // Check source using computed property
        #expect(markdown.contains("**Source:** From newsletter: Eater NY Weekly"))
        
        // Check tags with hashtags
        #expect(markdown.contains("**Tags:** #michelin #fine-dining #special-occasion"))
        
        // Check editorial notes
        #expect(markdown.contains("Three Michelin stars"))
        #expect(markdown.contains("Eric Ripert's legendary seafood temple"))
        
        // Check date saved
        #expect(markdown.contains("*Saved:"))
    }
    
    @Test("Markdown export - minimal restaurant")
    func testMarkdownExportMinimal() async throws {
        let service = ExportService.shared
        let restaurant = createMinimalRestaurant()
        
        let markdown = try await service.exportMarkdown([restaurant])
        
        #expect(markdown.contains("## Corner Pizza"))
        #expect(markdown.contains("**Location:** Brooklyn"))
        
        // Should not contain optional fields
        #expect(!markdown.contains("**Cuisine:**"))
        #expect(!markdown.contains("**Source:**"))
        #expect(!markdown.contains("**Tags:**"))
    }
    
    @Test("Markdown export - multiple restaurants")
    func testMarkdownExportMultiple() async throws {
        let service = ExportService.shared
        let restaurants = [
            createCompleteRestaurant(),
            createMinimalRestaurant()
        ]
        
        let markdown = try await service.exportMarkdown(restaurants)
        
        #expect(markdown.contains("**Total Records:** 2"))
        #expect(markdown.contains("## Le Bernardin"))
        #expect(markdown.contains("## Corner Pizza"))
        
        // Check separators
        let separatorCount = markdown.components(separatedBy: "---").count - 1
        #expect(separatorCount >= 3) // Header separator + 2 restaurant separators
    }
    
    @Test("Markdown export - empty array")
    func testMarkdownExportEmpty() async throws {
        let service = ExportService.shared
        
        let markdown = try await service.exportMarkdown([])
        
        #expect(markdown.contains("**Total Records:** 0"))
        #expect(markdown.contains("# Cularis Restaurant Export"))
    }
    
    // MARK: - CSV Export Tests
    
    @Test("CSV export - complete restaurant")
    func testCSVExportComplete() async throws {
        let service = ExportService.shared
        let restaurant = createCompleteRestaurant()
        
        let csv = try await service.exportCSV([restaurant])
        
        let lines = csv.components(separatedBy: "\n")
        #expect(lines.count == 2) // Header + 1 data row
        
        // Check header
        let header = lines[0]
        #expect(header.contains("Name"))
        #expect(header.contains("City"))
        #expect(header.contains("Cuisine Types"))
        #expect(header.contains("Coverage Status"))
        #expect(header.contains("Source Type"))
        #expect(header.contains("Editorial Notes"))
        
        // Check data row
        let dataRow = lines[1]
        #expect(dataRow.contains("Le Bernardin"))
        #expect(dataRow.contains("New York"))
        #expect(dataRow.contains("Midtown"))
        #expect(dataRow.contains("French | Seafood")) // Pipe-separated arrays
        #expect(dataRow.contains("reviewed"))
        #expect(dataRow.contains("newsletter"))
        #expect(dataRow.contains("Eater NY Weekly"))
    }
    
    @Test("CSV export - RFC 4180 escaping")
    func testCSVExportEscaping() async throws {
        let service = ExportService.shared
        let restaurant = createSpecialCharacterRestaurant()
        
        let csv = try await service.exportCSV([restaurant])
        
        let lines = csv.components(separatedBy: "\n")
        let dataRow = lines[1]
        
        // Check comma escaping (field should be quoted)
        #expect(dataRow.contains("\"Le Bistro, \"\"The Best\"\"\""))
        
        // Check newline escaping in editorial notes
        #expect(dataRow.contains("\"She said \"\"amazing\"\" food.\nGreat service, too!\""))
        
        // Check array with comma (should be within quotes)
        #expect(dataRow.contains("\"French | New, American\""))
    }
    
    @Test("CSV export - pipe-separated arrays")
    func testCSVExportArrays() async throws {
        let service = ExportService.shared
        let restaurant = createCompleteRestaurant()
        
        let csv = try await service.exportCSV([restaurant])
        
        let lines = csv.components(separatedBy: "\n")
        let dataRow = lines[1]
        
        // Cuisine types should be pipe-separated
        #expect(dataRow.contains("French | Seafood"))
        
        // Tags should be pipe-separated
        #expect(dataRow.contains("michelin | fine-dining | special-occasion"))
    }
    
    @Test("CSV export - empty optional fields")
    func testCSVExportEmptyFields() async throws {
        let service = ExportService.shared
        let restaurant = createMinimalRestaurant()
        
        let csv = try await service.exportCSV([restaurant])
        
        let lines = csv.components(separatedBy: "\n")
        let dataRow = lines[1]
        
        // Count commas to verify all fields are present (even if empty)
        let fieldCount = dataRow.components(separatedBy: ",").count
        let headerFieldCount = lines[0].components(separatedBy: ",").count
        #expect(fieldCount == headerFieldCount)
    }
    
    @Test("CSV export - multiple restaurants")
    func testCSVExportMultiple() async throws {
        let service = ExportService.shared
        let restaurants = [
            createCompleteRestaurant(),
            createMinimalRestaurant(),
            createSpecialCharacterRestaurant()
        ]
        
        let csv = try await service.exportCSV(restaurants)
        
        let lines = csv.components(separatedBy: "\n")
        #expect(lines.count == 4) // Header + 3 data rows
        
        #expect(lines[1].contains("Le Bernardin"))
        #expect(lines[2].contains("Corner Pizza"))
        #expect(lines[3].contains("Le Bistro"))
    }
    
    // MARK: - PDF Export Tests
    
    @Test("PDF export - complete restaurant")
    @MainActor
    func testPDFExportComplete() async throws {
        let service = ExportService.shared
        let restaurant = createCompleteRestaurant()
        
        let pdfData = try await service.exportPDF([restaurant])
        
        // Verify PDF data is not empty
        #expect(pdfData.count > 0)
        
        // Verify PDF is valid by creating a document
        guard let document = CGPDFDocument(
            CGDataProvider(data: pdfData as CFData)!
        ) else {
            Issue.record("Failed to create PDF document from data")
            return
        }
        
        // Check that PDF has at least one page
        #expect(document.numberOfPages >= 1)
    }
    
    @Test("PDF export - minimal restaurant")
    @MainActor
    func testPDFExportMinimal() async throws {
        let service = ExportService.shared
        let restaurant = createMinimalRestaurant()
        
        let pdfData = try await service.exportPDF([restaurant])
        
        #expect(pdfData.count > 0)
        
        guard let document = CGPDFDocument(
            CGDataProvider(data: pdfData as CFData)!
        ) else {
            Issue.record("Failed to create PDF document from data")
            return
        }
        
        #expect(document.numberOfPages >= 1)
    }
    
    @Test("PDF export - multiple restaurants")
    @MainActor
    func testPDFExportMultiple() async throws {
        let service = ExportService.shared
        let restaurants = Array(repeating: createCompleteRestaurant(), count: 10)
        
        let pdfData = try await service.exportPDF(restaurants)
        
        #expect(pdfData.count > 0)
        
        guard let document = CGPDFDocument(
            CGDataProvider(data: pdfData as CFData)!
        ) else {
            Issue.record("Failed to create PDF document from data")
            return
        }
        
        // With 10 restaurants, should span multiple pages
        #expect(document.numberOfPages >= 1)
    }
    
    @Test("PDF export - record limit enforcement")
    @MainActor
    func testPDFExportRecordLimit() async throws {
        let service = ExportService.shared
        
        // Create 1001 restaurants (exceeds limit of 1000)
        let restaurants = Array(repeating: createMinimalRestaurant(), count: 1001)
        
        do {
            _ = try await service.exportPDF(restaurants)
            Issue.record("Expected ExportError.tooManyRecords but no error was thrown")
        } catch let error as ExportError {
            if case .tooManyRecords(let count, let limit) = error {
                #expect(count == 1001)
                #expect(limit == 1000)
            } else {
                Issue.record("Expected tooManyRecords error but got: \(error)")
            }
        } catch {
            Issue.record("Expected ExportError but got: \(error)")
        }
    }
    
    @Test("PDF export - exactly at limit")
    @MainActor
    func testPDFExportAtLimit() async throws {
        let service = ExportService.shared
        
        // Create exactly 1000 restaurants (at the limit)
        let restaurants = Array(repeating: createMinimalRestaurant(), count: 1000)
        
        let pdfData = try await service.exportPDF(restaurants)
        
        #expect(pdfData.count > 0)
    }
    
    @Test("PDF export - page break handling")
    @MainActor
    func testPDFExportPageBreaks() async throws {
        let service = ExportService.shared
        
        // Create restaurants with long editorial notes to force page breaks
        var restaurants: [Restaurant] = []
        for i in 1...20 {
            var restaurant = createCompleteRestaurant()
            restaurant.editorialNotes = String(repeating: "This is a very long editorial note about an amazing restaurant. ", count: 20)
            restaurants.append(restaurant)
        }
        
        let pdfData = try await service.exportPDF(restaurants)
        
        guard let document = CGPDFDocument(
            CGDataProvider(data: pdfData as CFData)!
        ) else {
            Issue.record("Failed to create PDF document from data")
            return
        }
        
        // With long notes, should create multiple pages
        #expect(document.numberOfPages > 1)
    }
    
    // MARK: - Error Handling Tests
    
    @Test("ExportError - localized descriptions")
    func testExportErrorDescriptions() {
        let tooManyError = ExportError.tooManyRecords(count: 1500, limit: 1000)
        #expect(tooManyError.errorDescription?.contains("1500") == true)
        #expect(tooManyError.errorDescription?.contains("1000") == true)
        
        let mockError = NSError(domain: "test", code: 1)
        let renderError = ExportError.pdfRenderingFailed(underlyingError: mockError)
        #expect(renderError.errorDescription?.contains("PDF generation failed") == true)
        
        let memoryError = ExportError.insufficientMemory
        #expect(memoryError.errorDescription?.contains("memory") == true)
    }
    
    // MARK: - Integration Tests
    
    @Test("All formats produce output for same data")
    @MainActor
    func testAllFormatsIntegration() async throws {
        let service = ExportService.shared
        let restaurants = [
            createCompleteRestaurant(),
            createMinimalRestaurant()
        ]
        
        let markdown = try await service.exportMarkdown(restaurants)
        let csv = try await service.exportCSV(restaurants)
        let pdfData = try await service.exportPDF(restaurants)
        
        #expect(markdown.count > 0)
        #expect(csv.count > 0)
        #expect(pdfData.count > 0)
        
        // All should contain both restaurant names
        #expect(markdown.contains("Le Bernardin"))
        #expect(markdown.contains("Corner Pizza"))
        
        #expect(csv.contains("Le Bernardin"))
        #expect(csv.contains("Corner Pizza"))
    }
    
    @Test("Markdown format - computed property usage")
    func testMarkdownUsesComputedProperties() async throws {
        let service = ExportService.shared
        let restaurant = createCompleteRestaurant()
        
        let markdown = try await service.exportMarkdown([restaurant])
        
        // displaySourceAttribution computed property
        #expect(markdown.contains("From newsletter: Eater NY Weekly"))
        
        // formattedDateSaved computed property
        #expect(markdown.contains("*Saved:"))
    }
    
    @Test("CSV format - all coverage statuses")
    func testCSVAllCoverageStatuses() async throws {
        let service = ExportService.shared
        
        var restaurants: [Restaurant] = []
        for status in CoverageStatus.allCases {
            var restaurant = createMinimalRestaurant()
            restaurant.coverageStatus = status
            restaurants.append(restaurant)
        }
        
        let csv = try await service.exportCSV(restaurants)
        
        #expect(csv.contains("want-to-visit"))
        #expect(csv.contains("visited"))
        #expect(csv.contains("reviewed"))
        #expect(csv.contains("published"))
    }
    
    @Test("CSV format - all source types")
    func testCSVAllSourceTypes() async throws {
        let service = ExportService.shared
        
        var restaurants: [Restaurant] = []
        for sourceType in SourceType.allCases {
            var restaurant = createMinimalRestaurant()
            restaurant.sourceType = sourceType
            restaurants.append(restaurant)
        }
        
        let csv = try await service.exportCSV(restaurants)
        
        #expect(csv.contains("friend"))
        #expect(csv.contains("newsletter"))
        #expect(csv.contains("instagram"))
        #expect(csv.contains("tiktok"))
        #expect(csv.contains("press-trip"))
        #expect(csv.contains("other"))
    }
}
