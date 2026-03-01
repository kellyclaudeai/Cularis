//
//  SettingsView.swift
//  Cularis
//
//  Settings screen with sections for Account, Subscription, Export Defaults, and App Info
//  Story 8.1: Settings Screen UI
//

import SwiftUI

/// Settings screen displaying user account, subscription, export preferences, and app information
///
/// Sections:
/// - **Account:** Email display, sign out button
/// - **Subscription:** Current plan (Free/Pro), manage subscription link
/// - **Export Defaults:** Placeholder for Pro users (Story 8.4 will implement)
/// - **App Info:** App version, terms of use, privacy policy, contact support
///
/// Design per UX spec § 10: Grouped inset list style with Editorial Warmth palette.
/// Navigation integration via tab bar or menu (Story 8.5 will add navigation).
struct SettingsView: View {
    
    // MARK: - Environment
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    
    @State private var authService = AuthService.shared
    @State private var showingSignOutAlert = false
    @State private var showingRestoreAlert = false
    @State private var restoreResultMessage: String = ""
    @State private var showingSignOutErrorAlert = false
    @State private var signOutError: Error?
    @State private var isSigningOut = false
    
    // MARK: - Computed Properties
    
    /// User's email address (from AuthService or placeholder)
    private var userEmail: String {
        // Placeholder: In Story 8.2, fetch actual email from Supabase user metadata
        if let userId = authService.currentUserId {
            return "user-\(userId.uuidString.prefix(8))@example.com"
        }
        return "Not signed in"
    }
    
    /// Current subscription tier display name
    private var currentTier: String {
        // Placeholder: Story 8.3 will implement SubscriptionService to check actual tier
        // For now, default to "Free"
        return "Free (50 restaurants)"
    }
    
    /// Is user on Pro tier?
    private var isProUser: Bool {
        // Placeholder: Story 8.3 will implement SubscriptionService
        return false
    }
    
    /// App version string
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            List {
                // Section: Account
                accountSection
                
                // Section: Subscription
                subscriptionSection
                
                // Section: Export Defaults (Pro only)
                if isProUser {
                    exportDefaultsSection
                }
                
                // Section: App Info
                appInfoSection
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .background(
                // Editorial Warmth background
                Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0)
                    .ignoresSafeArea()
            )
            .scrollContentBackground(.hidden) // Allow custom background to show through
            .alert("Sign Out?", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Sign Out", role: .destructive, action: handleSignOut)
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .alert("Restore Purchases", isPresented: $showingRestoreAlert) {
                Button("OK") {
                    showingRestoreAlert = false
                }
            } message: {
                Text(restoreResultMessage)
            }
            .alert("Sign Out Failed", isPresented: $showingSignOutErrorAlert) {
                Button("Cancel", role: .cancel) {
                    showingSignOutErrorAlert = false
                    signOutError = nil
                }
                Button("Retry", action: performSignOut)
            } message: {
                if let error = signOutError {
                    Text(error.localizedDescription)
                } else {
                    Text("An unknown error occurred while signing out.")
                }
            }
        }
    }
    
    // MARK: - Account Section
    
    /// Account section with email display and sign out button
    private var accountSection: some View {
        Section {
            // Email (read-only)
            HStack {
                Text("Email")
                    .foregroundStyle(
                        Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                    )
                Spacer()
                Text(userEmail)
                    .foregroundStyle(
                        Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                    )
                    .font(.system(size: 15))
            }
            
            // Sign Out button
            Button(role: .destructive, action: {
                // Warning haptic
                let notification = UINotificationFeedbackGenerator()
                notification.notificationOccurred(.warning)
                showingSignOutAlert = true
            }) {
                HStack {
                    Spacer()
                    if isSigningOut {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.red)
                    } else {
                        Text("Sign Out")
                            .font(.system(size: 17, weight: .regular))
                    }
                    Spacer()
                }
            }
            .disabled(isSigningOut)
        } header: {
            Text("Account")
        }
    }
    
    // MARK: - Subscription Section
    
    /// Subscription section with current plan and manage subscription link
    private var subscriptionSection: some View {
        Section {
            // Current Tier
            HStack {
                Text("Subscription")
                    .foregroundStyle(
                        Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                    )
                Spacer()
                Text(currentTier)
                    .foregroundStyle(
                        Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                    )
                    .font(.system(size: 15))
            }
            
            // Manage Subscription (placeholder for Story 8.3)
            Button(action: handleManageSubscription) {
                HStack {
                    Text("Manage Subscription")
                        .foregroundStyle(
                            Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                        )
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                        )
                }
            }
            
            // Restore Purchases
            Button(action: handleRestorePurchases) {
                HStack {
                    Text("Restore Purchases")
                        .foregroundStyle(
                            Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                        )
                    Spacer()
                }
            }
        } header: {
            Text("Subscription")
        }
    }
    
    // MARK: - Export Defaults Section
    
    /// Export defaults section (Pro only, placeholder for Story 8.4)
    private var exportDefaultsSection: some View {
        Section {
            // Default Format
            Button(action: {
                // Placeholder: Story 8.4 will implement format picker
                print("Default format tapped")
            }) {
                HStack {
                    Text("Default Format")
                        .foregroundStyle(
                            Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                        )
                    Spacer()
                    Text("Markdown")
                        .foregroundStyle(
                            Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                        )
                        .font(.system(size: 15))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                        )
                }
            }
            
            // Default Fields
            Button(action: {
                // Placeholder: Story 8.4 will implement fields picker
                print("Default fields tapped")
            }) {
                HStack {
                    Text("Default Fields")
                        .foregroundStyle(
                            Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                        )
                    Spacer()
                    Text("All Fields")
                        .foregroundStyle(
                            Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                        )
                        .font(.system(size: 15))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                        )
                }
            }
        } header: {
            Text("Export Defaults")
        } footer: {
            Text("Customize your default export settings for quick exports.")
        }
    }
    
    // MARK: - App Info Section
    
    /// App info section with version, terms, privacy, and support
    private var appInfoSection: some View {
        Section {
            // Version (read-only)
            HStack {
                Text("Version")
                    .foregroundStyle(
                        Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                    )
                Spacer()
                Text(appVersion)
                    .foregroundStyle(
                        Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                    )
                    .font(.system(size: 15))
            }
            
            // Privacy Policy
            Link(destination: URL(string: "https://cularis.com/privacy")!) {
                HStack {
                    Text("Privacy Policy")
                        .foregroundStyle(
                            Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                        )
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                        )
                }
            }
            
            // Terms of Use
            Link(destination: URL(string: "https://cularis.com/terms")!) {
                HStack {
                    Text("Terms of Use")
                        .foregroundStyle(
                            Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                        )
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                        )
                }
            }
            
            // Contact Support
            Button(action: handleContactSupport) {
                HStack {
                    Text("Contact Support")
                        .foregroundStyle(
                            Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                        )
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                        )
                }
            }
        } header: {
            Text("About")
        }
    }
    
    // MARK: - Actions
    
    /// Handle sign out action - triggers confirmation alert
    private func handleSignOut() {
        performSignOut()
    }
    
    /// Perform actual sign out (can be called from confirmation or retry)
    private func performSignOut() {
        guard !isSigningOut else { return }
        
        isSigningOut = true
        
        Task {
            do {
                // Call AuthService to sign out
                try await authService.signOut()
                
                // Success haptic
                let notification = UINotificationFeedbackGenerator()
                notification.notificationOccurred(.success)
                
                // Auth state change will automatically navigate to auth screen
                // via SupabaseService.authState observable property
                isSigningOut = false
                
            } catch {
                // Failure haptic
                let notification = UINotificationFeedbackGenerator()
                notification.notificationOccurred(.error)
                
                // Store error and show error alert
                signOutError = error
                showingSignOutErrorAlert = true
                isSigningOut = false
            }
        }
    }
    
    /// Handle manage subscription action (placeholder for Story 8.3)
    private func handleManageSubscription() {
        // Selection haptic
        let selection = UISelectionFeedbackGenerator()
        selection.selectionChanged()
        
        // Placeholder: Story 8.3 will implement App Store subscription deeplink
        print("Manage subscription tapped (Story 8.3 will implement)")
        
        // TODO: Story 8.3 - Open App Store subscriptions
        // if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
        //     UIApplication.shared.open(url)
        // }
    }
    
    /// Handle restore purchases action
    private func handleRestorePurchases() {
        // Selection haptic
        let selection = UISelectionFeedbackGenerator()
        selection.selectionChanged()
        
        // Placeholder: Story 8.3 will implement StoreKit restore flow
        print("Restore purchases tapped (Story 8.3 will implement)")
        
        // Mock result for now
        restoreResultMessage = "No purchases found to restore."
        showingRestoreAlert = true
        
        // TODO: Story 8.3 - Implement StoreKit restore
        // Task {
        //     do {
        //         try await SubscriptionService.shared.restorePurchases()
        //         restoreResultMessage = "Purchases restored successfully!"
        //     } catch {
        //         restoreResultMessage = "Failed to restore purchases: \(error.localizedDescription)"
        //     }
        //     showingRestoreAlert = true
        // }
    }
    
    /// Handle contact support action
    private func handleContactSupport() {
        // Selection haptic
        let selection = UISelectionFeedbackGenerator()
        selection.selectionChanged()
        
        // Open Mail composer with support email
        if let url = URL(string: "mailto:support@cularis.com?subject=Cularis%20Support%20Request") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Preview

#Preview("Settings - Free User") {
    SettingsView()
}

#Preview("Settings - Pro User") {
    // Mock Pro user by modifying the isProUser computed property
    // In practice, Story 8.3 will inject SubscriptionService for preview
    SettingsView()
}
