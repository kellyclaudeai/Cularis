//
//  ExportService.swift
//  Cularis
//
//  Export service for generating Markdown, CSV, and PDF exports of restaurant data
//

import Foundation
import UIKit
import PDFKit

/// Service for exporting restaurant data to various formats (Markdown, CSV, PDF)
@Observable
final class ExportService {
    
    // MARK: - Shared Instance
    
    static let shared = ExportService()
    
    // MARK: - Constants
    
    private enum Constants {
        static let maxPDFRecords = 1000
        static let csvSeparator = ","
        static let csvArraySeparator = " | "
        static let pdfPageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4 size
        static let pdfMargin: CGFloat = 50
        static let pdfNameFontSize: CGFloat = 18
        static let pdfBodyFontSize: CGFloat = 12
    }
    
    // MARK: - Initialization
    
    private init() {}
    
    // MARK: - Markdown Export
    
    /// Export restaurants to Markdown format
    /// - Parameter restaurants: Array of restaurants to export
    /// - Returns: Markdown-formatted string with H2 headers per restaurant
    /// - Throws: ExportError if generation fails
    func exportMarkdown(_ restaurants: [Restaurant]) async throws -> String {
        var output = "# Cularis Restaurant Export\n\n"
        output += "**Exported:** \(Date().formatted(date: .long, time: .shortened))\n"
        output += "**Total Records:** \(restaurants.count)\n\n"
        output += "---\n\n"
        
        for restaurant in restaurants {
            output += "## \(restaurant.name)\n\n"
            
            // Location
            var locationParts: [String] = []
            if let neighborhood = restaurant.neighborhood {
                locationParts.append(neighborhood)
            }
            locationParts.append(restaurant.city)
            output += "**Location:** \(locationParts.joined(separator: ", "))\n"
            
            // Cuisine types
            if !restaurant.cuisineTypes.isEmpty {
                output += "**Cuisine:** \(restaurant.cuisineTypes.joined(separator: ", "))\n"
            }
            
            // Coverage status
            output += "**Status:** \(restaurant.coverageStatus.displayName)\n"
            
            // Source attribution using computed property
            if restaurant.sourceType != nil {
                output += "**Source:** \(restaurant.displaySourceAttribution)\n"
            }
            
            // Tags
            if !restaurant.tags.isEmpty {
                output += "**Tags:** \(restaurant.tags.map { "#\($0)" }.joined(separator: " "))\n"
            }
            
            // Editorial notes
            if let notes = restaurant.editorialNotes, !notes.isEmpty {
                output += "\n\(notes)\n"
            }
            
            // Date saved
            output += "\n*Saved: \(restaurant.formattedDateSaved)*\n"
            
            output += "\n---\n\n"
        }
        
        return output
    }
    
    // MARK: - CSV Export
    
    /// Export restaurants to CSV format (RFC 4180 compliant)
    /// - Parameter restaurants: Array of restaurants to export
    /// - Returns: CSV-formatted string with pipe-separated arrays
    /// - Throws: ExportError if generation fails
    func exportCSV(_ restaurants: [Restaurant]) async throws -> String {
        var rows: [[String]] = []
        
        // Header row
        let headers = [
            "Name",
            "City",
            "Neighborhood",
            "Cuisine Types",
            "Coverage Status",
            "Source Type",
            "Source Detail",
            "Tags",
            "Editorial Notes",
            "Date Saved"
        ]
        rows.append(headers)
        
        // Data rows
        for restaurant in restaurants {
            var row: [String] = []
            
            row.append(restaurant.name)
            row.append(restaurant.city)
            row.append(restaurant.neighborhood ?? "")
            
            // Pipe-separated for array values (simpler for Excel/Sheets than JSON)
            row.append(restaurant.cuisineTypes.joined(separator: Constants.csvArraySeparator))
            
            row.append(restaurant.coverageStatus.rawValue)
            row.append(restaurant.sourceType?.rawValue ?? "")
            row.append(restaurant.sourceDetail ?? "")
            
            row.append(restaurant.tags.joined(separator: Constants.csvArraySeparator))
            row.append(restaurant.editorialNotes ?? "")
            row.append(restaurant.formattedDateSaved)
            
            rows.append(row)
        }
        
        // Convert to RFC 4180 CSV (escape quotes, wrap fields with commas/newlines)
        return rows.map { row in
            row.map { field in
                escapeCSVField(field)
            }.joined(separator: Constants.csvSeparator)
        }.joined(separator: "\n")
    }
    
    /// Escape a CSV field according to RFC 4180
    /// - Parameter field: The field value to escape
    /// - Returns: Escaped and quoted field if necessary
    private func escapeCSVField(_ field: String) -> String {
        // Check if field contains comma, quote, or newline
        if field.contains(",") || field.contains("\"") || field.contains("\n") {
            // Escape quotes by doubling them
            let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
            // Wrap in quotes
            return "\"\(escaped)\""
        }
        return field
    }
    
    // MARK: - PDF Export
    
    /// Export restaurants to PDF format
    /// - Parameter restaurants: Array of restaurants to export (max 1000)
    /// - Returns: PDF data ready for sharing
    /// - Throws: ExportError if generation fails or record limit exceeded
    @MainActor
    func exportPDF(_ restaurants: [Restaurant]) async throws -> Data {
        // Enforce record limit for PDF (memory-intensive)
        guard restaurants.count <= Constants.maxPDFRecords else {
            throw ExportError.tooManyRecords(
                count: restaurants.count,
                limit: Constants.maxPDFRecords
            )
        }
        
        do {
            return try generatePDF(restaurants)
        } catch let error as ExportError {
            throw error
        } catch {
            throw ExportError.pdfRenderingFailed(underlyingError: error)
        }
    }
    
    /// Generate PDF using UIGraphicsPDFRenderer
    /// - Parameter restaurants: Array of restaurants to render
    /// - Returns: PDF data
    /// - Throws: Error if rendering fails
    @MainActor
    private func generatePDF(_ restaurants: [Restaurant]) throws -> Data {
        let pdfMetaData = [
            kCGPDFContextCreator: "Cularis",
            kCGPDFContextTitle: "Restaurant Export",
            kCGPDFContextAuthor: "Cularis Export Service"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = Constants.pdfPageRect
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            var yOffset: CGFloat = Constants.pdfMargin
            let margin = Constants.pdfMargin
            let contentWidth = pageRect.width - (margin * 2)
            
            // Title page
            context.beginPage()
            let titleFont = UIFont.boldSystemFont(ofSize: 24)
            let titleRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 40)
            "Cularis Restaurant Export".draw(in: titleRect, withAttributes: [.font: titleFont])
            yOffset += 50
            
            let metaFont = UIFont.systemFont(ofSize: 14)
            let dateText = "Exported: \(Date().formatted(date: .long, time: .shortened))"
            let dateRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 20)
            dateText.draw(in: dateRect, withAttributes: [.font: metaFont])
            yOffset += 25
            
            let countText = "Total Records: \(restaurants.count)"
            let countRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 20)
            countText.draw(in: countRect, withAttributes: [.font: metaFont])
            yOffset += 50
            
            // Restaurants
            for (index, restaurant) in restaurants.enumerated() {
                // Start new page if yOffset exceeds page height minus bottom margin
                if yOffset > pageRect.height - 150 {
                    context.beginPage()
                    yOffset = margin
                }
                
                // Restaurant name (bold, 18pt)
                let nameFont = UIFont.boldSystemFont(ofSize: Constants.pdfNameFontSize)
                let nameHeight = calculateTextHeight(
                    restaurant.name,
                    font: nameFont,
                    width: contentWidth
                )
                let nameRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: nameHeight)
                restaurant.name.draw(in: nameRect, withAttributes: [.font: nameFont])
                yOffset += nameHeight + 5
                
                // Body font for metadata
                let bodyFont = UIFont.systemFont(ofSize: Constants.pdfBodyFontSize)
                let bodyAttributes: [NSAttributedString.Key: Any] = [.font: bodyFont]
                
                // Location
                var locationParts: [String] = []
                if let neighborhood = restaurant.neighborhood {
                    locationParts.append(neighborhood)
                }
                locationParts.append(restaurant.city)
                let locationText = "Location: \(locationParts.joined(separator: ", "))"
                let locationRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 20)
                locationText.draw(in: locationRect, withAttributes: bodyAttributes)
                yOffset += 20
                
                // Cuisine types
                if !restaurant.cuisineTypes.isEmpty {
                    let cuisineText = "Cuisine: \(restaurant.cuisineTypes.joined(separator: ", "))"
                    let cuisineRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 20)
                    cuisineText.draw(in: cuisineRect, withAttributes: bodyAttributes)
                    yOffset += 20
                }
                
                // Coverage status
                let statusText = "Status: \(restaurant.coverageStatus.displayName)"
                let statusRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 20)
                statusText.draw(in: statusRect, withAttributes: bodyAttributes)
                yOffset += 20
                
                // Source attribution
                if restaurant.sourceType != nil {
                    let sourceText = "Source: \(restaurant.displaySourceAttribution)"
                    let sourceHeight = calculateTextHeight(
                        sourceText,
                        font: bodyFont,
                        width: contentWidth
                    )
                    let sourceRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: sourceHeight)
                    sourceText.draw(in: sourceRect, withAttributes: bodyAttributes)
                    yOffset += sourceHeight + 5
                }
                
                // Tags
                if !restaurant.tags.isEmpty {
                    let tagsText = "Tags: \(restaurant.tags.map { "#\($0)" }.joined(separator: " "))"
                    let tagsHeight = calculateTextHeight(
                        tagsText,
                        font: bodyFont,
                        width: contentWidth
                    )
                    let tagsRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: tagsHeight)
                    tagsText.draw(in: tagsRect, withAttributes: bodyAttributes)
                    yOffset += tagsHeight + 5
                }
                
                // Editorial notes (wrap text if long)
                if let notes = restaurant.editorialNotes, !notes.isEmpty {
                    let notesText = NSAttributedString(string: notes, attributes: bodyAttributes)
                    let notesSize = notesText.boundingRect(
                        with: CGSize(width: contentWidth, height: .greatestFiniteMagnitude),
                        options: [.usesLineFragmentOrigin],
                        context: nil
                    )
                    
                    // Check if notes will fit on current page
                    if yOffset + notesSize.height > pageRect.height - margin {
                        context.beginPage()
                        yOffset = margin
                    }
                    
                    let notesRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: notesSize.height)
                    notesText.draw(in: notesRect)
                    yOffset += notesSize.height + 10
                }
                
                // Date saved
                let dateText = "Saved: \(restaurant.formattedDateSaved)"
                let dateRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 20)
                dateText.draw(in: dateRect, withAttributes: [
                    .font: UIFont.italicSystemFont(ofSize: Constants.pdfBodyFontSize)
                ])
                yOffset += 20
                
                // Separator line (unless last item)
                if index < restaurants.count - 1 {
                    yOffset += 10
                    context.cgContext.setStrokeColor(UIColor.lightGray.cgColor)
                    context.cgContext.setLineWidth(0.5)
                    context.cgContext.move(to: CGPoint(x: margin, y: yOffset))
                    context.cgContext.addLine(to: CGPoint(x: pageRect.width - margin, y: yOffset))
                    context.cgContext.strokePath()
                    yOffset += 20
                }
            }
        }
        
        return data
    }
    
    /// Calculate text height for a given string, font, and width
    /// - Parameters:
    ///   - text: The text to measure
    ///   - font: The font to use
    ///   - width: The maximum width
    /// - Returns: The calculated height
    private func calculateTextHeight(_ text: String, font: UIFont, width: CGFloat) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let attributedText = NSAttributedString(string: text, attributes: attributes)
        let size = attributedText.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin],
            context: nil
        )
        return ceil(size.height)
    }
}

// MARK: - Export Error

/// Errors that can occur during export operations
enum ExportError: LocalizedError {
    case tooManyRecords(count: Int, limit: Int)
    case pdfRenderingFailed(underlyingError: Error)
    case insufficientMemory
    
    var errorDescription: String? {
        switch self {
        case .tooManyRecords(let count, let limit):
            return "Cannot export \(count) records. Maximum is \(limit). Please apply filters to reduce record count."
        case .pdfRenderingFailed(let error):
            return "PDF generation failed: \(error.localizedDescription). Try exporting to Markdown or CSV instead."
        case .insufficientMemory:
            return "Not enough memory to complete export. Close other apps and try again."
        }
    }
}
