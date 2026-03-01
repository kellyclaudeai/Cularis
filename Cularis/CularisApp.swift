//
//  CularisApp.swift
//  Cularis
//
//  Main app entry point with SwiftData ModelContainer configuration
//

import SwiftUI
import SwiftData

@main
struct CularisApp: App {
    
    // MARK: - ModelContainer Configuration
    
    /// Shared ModelContainer for SwiftData persistence
    /// Configured with automatic migration and document directory storage
    let modelContainer: ModelContainer
    
    // MARK: - State
    
    @State private var showInitializationError = false
    @State private var initializationError: Error?
    
    // MARK: - Initialization
    
    init() {
        // Validate configuration on app launch (fail fast if missing)
        Config.validate()
        
        // Initialize Supabase service singleton
        _ = SupabaseService.shared
        
        // Configure ModelContainer with Restaurant model
        do {
            modelContainer = try Self.makeModelContainer(isInMemory: false)
        } catch {
            // Graceful fallback: initialize with in-memory container
            print("⚠️ ModelContainer initialization failed: \(error.localizedDescription)")
            print("   Falling back to in-memory storage (data will not persist)")
            
            // Store error for user-facing alert
            initializationError = error
            showInitializationError = true
            
            // Create fallback in-memory container
            do {
                modelContainer = try Self.makeModelContainer(isInMemory: true)
            } catch {
                // Critical failure: cannot proceed without any storage
                fatalError("Critical error: Unable to initialize ModelContainer: \(error)")
            }
        }
    }
    
    // MARK: - Scene
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(modelContainer)
                .alert("Storage Initialization Failed", isPresented: $showInitializationError) {
                    Button("OK") {
                        showInitializationError = false
                    }
                } message: {
                    Text("""
                        Unable to initialize persistent storage. Your data will not be saved after closing the app.
                        
                        Error: \(initializationError?.localizedDescription ?? "Unknown error")
                        
                        Please ensure you have sufficient storage space and restart the app.
                        """)
                }
        }
    }
    
    // MARK: - ModelContainer Factory
    
    /// Creates ModelContainer with specified configuration
    /// - Parameter isInMemory: If true, uses in-memory storage (for tests or fallback)
    /// - Returns: Configured ModelContainer
    /// - Throws: ModelContainer initialization errors
    static func makeModelContainer(isInMemory: Bool) throws -> ModelContainer {
        // Define schema with Restaurant model
        let schema = Schema([
            Restaurant.self
        ])
        
        // Configure persistence
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: isInMemory,
            allowsSave: true,
            cloudKitDatabase: .none // Supabase handles cloud sync, not CloudKit
        )
        
        // Create container with automatic migration
        let container = try ModelContainer(
            for: schema,
            configurations: [modelConfiguration]
        )
        
        // Log container initialization
        if isInMemory {
            print("✅ ModelContainer initialized (in-memory mode)")
        } else {
            print("✅ ModelContainer initialized (persistent storage)")
            print("   Storage location: \(modelConfiguration.url.path)")
        }
        
        return container
    }
}
