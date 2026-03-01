//
//  ExportButton.swift
//  Cularis
//
//  Export button with format selection sheet and share sheet integration
//  Story 5.2: Export Button UI
//

import SwiftUI
import UniformTypeIdentifiers

/// Export button with format selection and share sheet integration
///
/// Features:
/// - Toolbar button with share icon (square.and.arrow.up)
/// - Format selection sheet: Markdown, CSV, PDF
/// - Loading state during export
/// - Error handling with retry option
/// - Share sheet integration
struct ExportButton: View {
    
    // MARK: - Properties
    
    /// Restaurants to export
    let restaurants: [Restaurant]
    
    /// Export service instance
    private let exportService = ExportService.shared
    
    // MARK: - State
    
    /// Format selection sheet presentation state
    @State private var showingFormatSheet = false
    
    /// Share sheet presentation state
    @State private var showingShareSheet = false
    
    /// Error alert presentation state
    @State private var showingErrorAlert = false
    
    /// Loading state during export
    @State private var isExporting = false
    
    /// Current error message
    @State private var errorMessage: String?
    
    /// Last selected format (for retry)
    @State private var selectedFormat: ExportFormat?
    
    /// Share sheet item
    @State private var shareItem: ShareItem?
    
    // MARK: - Body
    
    var body: some View {
        Button {
            showingFormatSheet = true
        } label: {
            if isExporting {
                ProgressView()
                    .progressViewStyle(.circular)
            } else {
                Image(systemName: "square.and.arrow.up")
            }
        }
        .disabled(isExporting || restaurants.isEmpty)
        .confirmationDialog(
            "Export Format",
            isPresented: $showingFormatSheet,
            titleVisibility: .visible
        ) {
            Button {
                Task {
                    await handleExport(format: .markdown)
                }
            } label: {
                Label("Markdown", systemImage: "doc.text")
            }
            
            Button {
                Task {
                    await handleExport(format: .csv)
                }
            } label: {
                Label("CSV", systemImage: "tablecells")
            }
            
            Button {
                Task {
                    await handleExport(format: .pdf)
                }
            } label: {
                Label("PDF", systemImage: "doc.richtext")
            }
            
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Choose an export format for \(restaurants.count) restaurant\(restaurants.count == 1 ? "" : "s")")
        }
        .sheet(item: $shareItem) { item in
            ShareSheet(items: [item.url])
        }
        .alert("Export Failed", isPresented: $showingErrorAlert) {
            if let format = selectedFormat {
                Button("Retry") {
                    Task {
                        await handleExport(format: format)
                    }
                }
            }
            Button("OK", role: .cancel) {}
        } message: {
            if let message = errorMessage {
                Text(message)
            }
        }
    }
    
    // MARK: - Export Handler
    
    /// Handle export for selected format
    /// - Parameter format: Export format (Markdown, CSV, or PDF)
    @MainActor
    private func handleExport(format: ExportFormat) async {
        selectedFormat = format
        isExporting = true
        errorMessage = nil
        
        do {
            let item = try await performExport(format: format)
            shareItem = item
            showingShareSheet = true
        } catch {
            errorMessage = error.localizedDescription
            showingErrorAlert = true
        }
        
        isExporting = false
    }
    
    /// Perform export and create share item
    /// - Parameter format: Export format
    /// - Returns: ShareItem ready for share sheet
    @MainActor
    private func performExport(format: ExportFormat) async throws -> ShareItem {
        let timestamp = Date().formatted(.iso8601)
            .replacingOccurrences(of: ":", with: "-")
        
        switch format {
        case .markdown:
            let content = try await exportService.exportMarkdown(restaurants)
            let filename = "cularis-export-\(timestamp).md"
            let url = try writeToTemporaryFile(content: content, filename: filename)
            return ShareItem(url: url, contentType: .markdown)
            
        case .csv:
            let content = try await exportService.exportCSV(restaurants)
            let filename = "cularis-export-\(timestamp).csv"
            let url = try writeToTemporaryFile(content: content, filename: filename)
            return ShareItem(url: url, contentType: .commaSeparatedText)
            
        case .pdf:
            let data = try await exportService.exportPDF(restaurants)
            let filename = "cularis-export-\(timestamp).pdf"
            let url = try writeToTemporaryFile(data: data, filename: filename)
            return ShareItem(url: url, contentType: .pdf)
        }
    }
    
    /// Write string content to temporary file
    /// - Parameters:
    ///   - content: String content to write
    ///   - filename: Filename for temporary file
    /// - Returns: URL of temporary file
    private func writeToTemporaryFile(content: String, filename: String) throws -> URL {
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(filename)
        try content.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
    
    /// Write data to temporary file
    /// - Parameters:
    ///   - data: Data to write
    ///   - filename: Filename for temporary file
    /// - Returns: URL of temporary file
    private func writeToTemporaryFile(data: Data, filename: String) throws -> URL {
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(filename)
        try data.write(to: fileURL)
        return fileURL
    }
}

// MARK: - Export Format

/// Export format options
enum ExportFormat {
    case markdown
    case csv
    case pdf
}

// MARK: - Share Item

/// Share sheet item with URL and content type
struct ShareItem: Identifiable {
    let id = UUID()
    let url: URL
    let contentType: UTType
}

// MARK: - Share Sheet

/// UIKit share sheet wrapper for SwiftUI
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}

// MARK: - Preview

#Preview("Export Button - Single Restaurant") {
    NavigationStack {
        VStack {
            Text("Export button in toolbar")
                .navigationTitle("Restaurant Detail")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        ExportButton(restaurants: [
                            Restaurant(
                                userId: UUID(),
                                name: "Chez Panisse",
                                cuisineTypes: ["French", "California"],
                                neighborhood: "Berkeley",
                                city: "Berkeley",
                                coverageStatus: .reviewed,
                                sourceType: .newsletter,
                                sourceDetail: "Eater SF",
                                editorialNotes: "Alice Waters' legendary farm-to-table restaurant.",
                                tags: ["fine-dining", "date-night"]
                            )
                        ])
                    }
                }
        }
    }
}

#Preview("Export Button - Multiple Restaurants") {
    NavigationStack {
        VStack {
            Text("Export button in toolbar")
                .navigationTitle("All Restaurants")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        ExportButton(restaurants: [
                            Restaurant(
                                userId: UUID(),
                                name: "Chez Panisse",
                                cuisineTypes: ["French"],
                                city: "Berkeley"
                            ),
                            Restaurant(
                                userId: UUID(),
                                name: "Tartine Bakery",
                                cuisineTypes: ["Bakery"],
                                city: "San Francisco"
                            ),
                            Restaurant(
                                userId: UUID(),
                                name: "State Bird Provisions",
                                cuisineTypes: ["American"],
                                city: "San Francisco"
                            )
                        ])
                    }
                }
        }
    }
}

#Preview("Export Button - Empty List") {
    NavigationStack {
        VStack {
            Text("Export button should be disabled")
                .navigationTitle("No Restaurants")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        ExportButton(restaurants: [])
                    }
                }
        }
    }
}
