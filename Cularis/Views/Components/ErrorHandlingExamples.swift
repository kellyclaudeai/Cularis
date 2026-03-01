//
//  ErrorHandlingExamples.swift
//  Cularis
//
//  Example implementations showing how to use ErrorAlertView and ErrorBannerView
//  These examples demonstrate proper error handling patterns throughout the app
//

import SwiftUI

// MARK: - Example 1: Sign In Screen with Blocking Alert

struct SignInScreenExample: View {
    @State private var email = ""
    @State private var password = ""
    @State private var error: AppError?
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    SecureField("Password", text: $password)
                        .textContentType(.password)
                }
                
                Section {
                    Button {
                        signIn()
                    } label: {
                        if isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Sign In")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(email.isEmpty || password.isEmpty || isLoading)
                }
            }
            .navigationTitle("Sign In")
            // Use errorAlert for blocking errors (auth failures, critical network issues)
            .errorAlert(error: $error) { error in
                // Retry the sign-in operation
                signIn()
            }
        }
    }
    
    private func signIn() {
        isLoading = true
        
        Task {
            do {
                _ = try await AuthService.shared.signIn(email: email, password: password)
                // Navigate to main app on success
            } catch let authError as AuthService.AuthError {
                // Convert to AppError and show alert
                error = AppError.from(authError)
            } catch {
                // Generic error handling
                error = AppError.from(error)
            }
            
            isLoading = false
        }
    }
}

// MARK: - Example 2: Restaurant List with Non-Blocking Banner

struct RestaurantListExample: View {
    @State private var restaurants: [Restaurant] = []
    @State private var error: AppError?
    @State private var isSyncing = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(restaurants) { restaurant in
                    RestaurantRowView(restaurant: restaurant)
                }
            }
            .navigationTitle("Restaurants")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        syncRestaurants()
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath")
                    }
                    .disabled(isSyncing)
                }
            }
            // Use errorBanner for non-blocking errors (sync delays, minor network glitches)
            .errorBanner(error: $error) { error in
                // Retry the sync operation
                syncRestaurants()
            }
        }
        .onAppear {
            syncRestaurants()
        }
    }
    
    private func syncRestaurants() {
        isSyncing = true
        
        Task {
            do {
                _ = try await SyncService.shared.syncNow()
                // Successfully synced
                error = nil
            } catch let syncError as Cularis.SyncError {
                // Convert to AppError and show banner
                let appError = AppError.from(syncError)
                
                // Only show banner for non-blocking errors
                if !appError.isBlocking {
                    error = appError
                }
            } catch {
                // Generic error handling
                let appError = AppError.from(error)
                
                if !appError.isBlocking {
                    error = appError
                }
            }
            
            isSyncing = false
        }
    }
}

// MARK: - Example 3: Smart Error Handling (Alert vs Banner)

struct SmartErrorHandlingExample: View {
    @State private var blockingError: AppError?
    @State private var nonBlockingError: AppError?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Smart Error Handling")
                    .font(.title)
                
                Text("The app automatically determines whether to show an alert (blocking) or banner (non-blocking) based on the error type.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Divider()
                
                // Blocking errors
                VStack(spacing: 12) {
                    Text("Blocking Errors (Alert)")
                        .font(.headline)
                    
                    Button("Network - No Connection") {
                        blockingError = .network(.noConnection)
                    }
                    
                    Button("Auth - Unauthorized") {
                        blockingError = .auth(.unauthorized)
                    }
                    
                    Button("Network - Server Error") {
                        blockingError = .network(.serverError)
                    }
                }
                
                Divider()
                
                // Non-blocking errors
                VStack(spacing: 12) {
                    Text("Non-Blocking Errors (Banner)")
                        .font(.headline)
                    
                    Button("Sync - Offline") {
                        nonBlockingError = .sync(.offline)
                    }
                    
                    Button("Network - Timeout") {
                        nonBlockingError = .network(.timeout)
                    }
                    
                    Button("Sync - Upload Failed") {
                        nonBlockingError = .sync(.uploadFailed)
                    }
                }
            }
            .padding()
            .navigationTitle("Error Handling")
            // Alert for blocking errors
            .errorAlert(error: $blockingError) { error in
                print("Retry blocking error: \(error.title)")
            }
            // Banner for non-blocking errors
            .errorBanner(error: $nonBlockingError) { error in
                print("Retry non-blocking error: \(error.title)")
            }
        }
    }
}

// MARK: - Example 4: Network Request with Retry Logic

struct NetworkRequestExample: View {
    @State private var data: [String] = []
    @State private var error: AppError?
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Loading...")
                } else if data.isEmpty {
                    ContentUnavailableView {
                        Label("No Data", systemImage: "tray")
                    } description: {
                        Text("Tap the refresh button to load data")
                    }
                } else {
                    List(data, id: \.self) { item in
                        Text(item)
                    }
                }
            }
            .navigationTitle("Network Example")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        loadData()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(isLoading)
                }
            }
            // Use banner for network errors (with retry)
            .errorBanner(error: $error) { error in
                loadData()
            }
        }
        .onAppear {
            loadData()
        }
    }
    
    private func loadData() {
        isLoading = true
        error = nil
        
        Task {
            do {
                // Use executeWithRetry for automatic retry logic
                let result: [String] = try await SupabaseService.shared.executeWithRetry {
                    // Simulate network request
                    try await Task.sleep(nanoseconds: 1_000_000_000)
                    return ["Item 1", "Item 2", "Item 3"]
                }
                
                data = result
            } catch let networkError as SupabaseService.NetworkError {
                error = AppError.from(networkError)
            } catch {
                error = AppError.from(error)
            }
            
            isLoading = false
        }
    }
}

// MARK: - Helper View for Example 2

private struct RestaurantRowView: View {
    let restaurant: Restaurant
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(restaurant.name)
                .font(.headline)
            
            Text(restaurant.city)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Preview

#Preview("Sign In Example") {
    SignInScreenExample()
}

#Preview("Restaurant List Example") {
    RestaurantListExample()
}

#Preview("Smart Error Handling") {
    SmartErrorHandlingExample()
}

#Preview("Network Request Example") {
    NetworkRequestExample()
}
