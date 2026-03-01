import Foundation
import Supabase
import Auth
import Security
import Observation

/// Supabase service singleton
/// 
/// Provides:
/// - Singleton access to Supabase client
/// - Auth state observation (sign-in/sign-out events)
/// - Session management (Keychain storage/restore)
/// - Network error handling with exponential backoff retry
@MainActor
@Observable
final class SupabaseService {
    
    // MARK: - Singleton
    
    /// Shared singleton instance
    static let shared = SupabaseService()
    
    // MARK: - Properties
    
    /// Supabase client instance
    let client: SupabaseClient
    
    /// Current auth session
    private(set) var session: Session?
    
    /// Auth state
    private(set) var authState: AuthState = .unauthenticated
    
    /// Connection state
    private(set) var connectionState: ConnectionState = .disconnected
    
    // MARK: - Types
    
    enum AuthState {
        case unauthenticated
        case authenticated(userId: UUID)
        case error(Error)
    }
    
    enum ConnectionState {
        case disconnected
        case connecting
        case connected
        case error(Error)
    }
    
    // MARK: - Keychain Keys
    
    private enum KeychainKey {
        static let accessToken = "com.kellyclaudeai.cularis.accessToken"
        static let refreshToken = "com.kellyclaudeai.cularis.refreshToken"
    }
    
    // MARK: - Initialization
    
    private init() {
        // Initialize Supabase client
        self.client = SupabaseClient(
            supabaseURL: Config.supabaseURL,
            supabaseKey: Config.supabaseAnonKey,
            options: SupabaseClientOptions(
                auth: .init(
                    flowType: .pkce
                )
            )
        )
        
        // Set up auth state listener
        Task {
            await setupAuthStateListener()
        }
        
        // Attempt to restore session from storage
        Task {
            await restoreSession()
        }
    }
    
    // MARK: - Auth State Management
    
    /// Set up auth state change listener
    private func setupAuthStateListener() async {
        for await (event, session) in client.auth.authStateChanges {
            await handleAuthStateChange(event: event, session: session)
        }
    }
    
    /// Handle auth state change events
    private func handleAuthStateChange(event: AuthChangeEvent, session: Session?) async {
        switch event {
        case .signedIn, .tokenRefreshed, .userUpdated:
            if let session = session {
                self.session = session
                if let userId = UUID(uuidString: session.user.id.uuidString) {
                    self.authState = .authenticated(userId: userId)
                    await storeSession(session)
                }
            }
            
        case .signedOut:
            self.session = nil
            self.authState = .unauthenticated
            await clearSession()
            
        case .passwordRecovery, .userDeleted:
            self.session = nil
            self.authState = .unauthenticated
            await clearSession()
            
        case .mfaChallengeVerified:
            break // MFA not implemented in MVP
            
        @unknown default:
            break // Handle future auth events
        }
    }
    
    // MARK: - Session Management (Keychain)
    
    /// Store session tokens in Keychain
    private func storeSession(_ session: Session) async {
        await storeInKeychain(key: KeychainKey.accessToken, value: session.accessToken)
        await storeInKeychain(key: KeychainKey.refreshToken, value: session.refreshToken)
    }
    
    /// Restore session from client storage
    private func restoreSession() async {
        // Session restoration is handled automatically by Supabase SDK
        do {
            let session = try await client.auth.session
            self.session = session
            if let userId = UUID(uuidString: session.user.id.uuidString) {
                self.authState = .authenticated(userId: userId)
            }
        } catch {
            // No valid session to restore
            self.authState = .unauthenticated
        }
    }
    
    /// Clear session from Keychain
    private func clearSession() async {
        await deleteFromKeychain(key: KeychainKey.accessToken)
        await deleteFromKeychain(key: KeychainKey.refreshToken)
    }
    
    // MARK: - Keychain Operations
    
    /// Store value in Keychain
    private func storeInKeychain(key: String, value: String) async {
        let data = Data(value.utf8)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlocked
        ]
        
        // Delete existing item first
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status != errSecSuccess {
            print("⚠️ Keychain store failed for key '\(key)': \(status)")
        }
    }
    
    /// Retrieve value from Keychain
    private func retrieveFromKeychain(key: String) async -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return value
    }
    
    /// Delete value from Keychain
    private func deleteFromKeychain(key: String) async {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
    
    // MARK: - Network Error Handling with Retry Logic
    
    /// Execute a network request with retry logic
    /// - Parameters:
    ///   - maxRetries: Maximum number of retry attempts (default: 3)
    ///   - operation: Async operation to execute
    /// - Returns: Result of the operation
    /// - Throws: Error if all retries fail
    func executeWithRetry<T>(
        maxRetries: Int = 3,
        operation: @escaping () async throws -> T
    ) async throws -> T {
        var lastError: Error?
        
        for attempt in 0..<maxRetries {
            do {
                let result = try await operation()
                
                // Success — reset connection state
                if case .error = connectionState {
                    connectionState = .connected
                }
                
                return result
                
            } catch {
                lastError = error
                
                // Check if error is retryable
                guard isRetryableError(error) else {
                    // Non-retryable error — fail immediately
                    connectionState = .error(error)
                    throw error
                }
                
                // Calculate exponential backoff: 1s, 2s, 4s
                let delay = pow(2.0, Double(attempt))
                
                print("⚠️ Network error (attempt \(attempt + 1)/\(maxRetries)): \(error.localizedDescription)")
                print("   Retrying in \(delay)s...")
                
                // Wait before retrying
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
        }
        
        // All retries failed
        if let error = lastError {
            connectionState = .error(error)
            throw NetworkError.maxRetriesExceeded(underlyingError: error)
        }
        
        throw NetworkError.maxRetriesExceeded(underlyingError: nil)
    }
    
    /// Check if an error is retryable
    private func isRetryableError(_ error: Error) -> Bool {
        // Check for network errors
        if let urlError = error as? URLError {
            switch urlError.code {
            case .timedOut, .cannotConnectToHost, .networkConnectionLost,
                 .notConnectedToInternet, .dnsLookupFailed:
                return true
            default:
                return false
            }
        }
        
        // Check for HTTP errors (5xx server errors and 429 rate limit)
        let errorString = String(describing: error)
        if errorString.contains("5") && errorString.contains("0") {
            return true // Rough check for 500-level errors
        }
        if errorString.contains("429") {
            return true
        }
        
        return false
    }
    
    // MARK: - Error Types
    
    enum NetworkError: LocalizedError {
        case maxRetriesExceeded(underlyingError: Error?)
        case invalidConfiguration
        
        var errorDescription: String? {
            switch self {
            case .maxRetriesExceeded(let error):
                if let error = error {
                    return "Network request failed after multiple retries: \(error.localizedDescription)"
                }
                return "Network request failed after multiple retries"
            case .invalidConfiguration:
                return "Supabase client not configured. Check Config.swift."
            }
        }
    }
}
