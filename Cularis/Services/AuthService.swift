import Foundation
import Supabase
import Observation
import AuthenticationServices

/// Authentication service for email/password and Apple Sign In authentication
///
/// Provides:
/// - Email sign-up with password validation
/// - Email sign-in with error handling
/// - Apple Sign In with ASAuthorizationController
/// - Password reset flow (send reset email)
/// - Sign-out functionality
/// - Integration with SupabaseService for auth state management
@MainActor
@Observable
final class AuthService: NSObject {
    
    // MARK: - Singleton
    
    /// Shared singleton instance
    static let shared = AuthService()
    
    // MARK: - Properties
    
    /// Current authentication state (from SupabaseService)
    var authState: SupabaseService.AuthState {
        SupabaseService.shared.authState
    }
    
    /// Current user ID (if authenticated)
    var currentUserId: UUID? {
        if case .authenticated(let userId) = authState {
            return userId
        }
        return nil
    }
    
    /// Is user currently authenticated?
    var isAuthenticated: Bool {
        if case .authenticated = authState {
            return true
        }
        return false
    }
    
    // MARK: - Dependencies
    
    private let supabaseService = SupabaseService.shared
    
    // MARK: - Apple Sign In Continuation
    
    /// Continuation for Apple Sign In flow
    private var appleSignInContinuation: CheckedContinuation<Session, Error>?
    
    // MARK: - Keychain Keys
    
    private enum KeychainKey {
        static let appleUserIdentifier = "com.kellyclaudeai.cularis.appleUserIdentifier"
    }
    
    // MARK: - Initialization
    
    private override init() {
        super.init()
    }
    
    // MARK: - Sign Up
    
    /// Sign up a new user with email and password
    /// - Parameters:
    ///   - email: User's email address
    ///   - password: User's password (must meet strength requirements)
    /// - Returns: Session on success
    /// - Throws: AuthError if validation fails or sign-up fails
    func signUp(email: String, password: String) async throws -> Session {
        // Validate email format
        guard isValidEmail(email) else {
            throw AuthError.invalidEmail
        }
        
        // Validate password strength
        guard isValidPassword(password) else {
            throw AuthError.weakPassword
        }
        
        // Execute sign-up with retry logic
        return try await supabaseService.executeWithRetry {
            let response = try await self.supabaseService.client.auth.signUp(
                email: email,
                password: password
            )
            guard let session = response.session else {
                throw AuthError.signUpFailed
            }
            return session
        }
    }
    
    // MARK: - Sign In
    
    /// Sign in an existing user with email and password
    /// - Parameters:
    ///   - email: User's email address
    ///   - password: User's password
    /// - Returns: Session on success
    /// - Throws: AuthError if credentials are invalid or sign-in fails
    func signIn(email: String, password: String) async throws -> Session {
        // Validate email format
        guard isValidEmail(email) else {
            throw AuthError.invalidEmail
        }
        
        // Execute sign-in with retry logic
        return try await supabaseService.executeWithRetry {
            try await self.supabaseService.client.auth.signIn(
                email: email,
                password: password
            )
        }
    }
    
    // MARK: - Password Reset
    
    /// Send password reset email to user
    /// - Parameter email: User's email address
    /// - Throws: AuthError if email is invalid or reset fails
    func resetPassword(email: String) async throws {
        // Validate email format
        guard isValidEmail(email) else {
            throw AuthError.invalidEmail
        }
        
        // Execute password reset with retry logic
        try await supabaseService.executeWithRetry {
            try await self.supabaseService.client.auth.resetPasswordForEmail(email)
        }
    }
    
    // MARK: - Sign Out
    
    /// Sign out the current user
    /// - Throws: AuthError if sign-out fails
    func signOut() async throws {
        try await supabaseService.executeWithRetry {
            try await self.supabaseService.client.auth.signOut()
        }
    }
    
    // MARK: - Apple Sign In
    
    /// Sign in with Apple using ASAuthorizationController
    /// - Returns: Session on success
    /// - Throws: AuthError if sign-in fails
    func signInWithApple() async throws -> Session {
        return try await withCheckedThrowingContinuation { continuation in
            self.appleSignInContinuation = continuation
            
            let appleIDProvider = ASAuthorizationAppleIDProvider()
            let request = appleIDProvider.createRequest()
            request.requestedScopes = [.fullName, .email]
            
            let authorizationController = ASAuthorizationController(authorizationRequests: [request])
            authorizationController.delegate = self
            authorizationController.performRequests()
        }
    }
    
    /// Check if user has existing Apple Sign In credential (for silent re-auth)
    /// - Returns: true if valid credential exists in Keychain
    func hasAppleSignInCredential() async -> Bool {
        guard let userIdentifier = retrieveFromKeychain(key: KeychainKey.appleUserIdentifier) else {
            return false
        }
        
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        do {
            let credentialState = try await appleIDProvider.credentialState(forUserID: userIdentifier)
            return credentialState == .authorized
        } catch {
            return false
        }
    }
    
    /// Perform silent Apple Sign In (using existing credential)
    /// - Returns: Session on success
    /// - Throws: AuthError if silent sign-in fails or no credential exists
    func signInWithAppleSilent() async throws -> Session {
        guard let userIdentifier = retrieveFromKeychain(key: KeychainKey.appleUserIdentifier) else {
            throw AuthError.appleSignInNoCredential
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            self.appleSignInContinuation = continuation
            
            let appleIDProvider = ASAuthorizationAppleIDProvider()
            let request = appleIDProvider.createRequest()
            request.user = userIdentifier
            
            let authorizationController = ASAuthorizationController(authorizationRequests: [request])
            authorizationController.delegate = self
            authorizationController.performRequests()
        }
    }
    
    // MARK: - ASAuthorizationControllerDelegate
    
    /// Handle successful Apple Sign In authorization
    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        Task { @MainActor in
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                appleSignInContinuation?.resume(throwing: AuthError.appleSignInInvalidCredential)
                appleSignInContinuation = nil
                return
            }
            
            // Extract identity token
            guard let identityTokenData = appleIDCredential.identityToken,
                  let identityToken = String(data: identityTokenData, encoding: .utf8) else {
                appleSignInContinuation?.resume(throwing: AuthError.appleSignInNoToken)
                appleSignInContinuation = nil
                return
            }
            
            do {
                // Exchange Apple ID token with Supabase
                let session = try await supabaseService.executeWithRetry {
                    try await self.supabaseService.client.auth.signInWithIdToken(
                        credentials: .init(
                            provider: .apple,
                            idToken: identityToken
                        )
                    )
                }
                
                // Store user identifier in Keychain for silent re-auth
                self.storeInKeychain(key: KeychainKey.appleUserIdentifier, value: appleIDCredential.user)
                
                // Resume continuation with session
                appleSignInContinuation?.resume(returning: session)
                appleSignInContinuation = nil
                
            } catch {
                appleSignInContinuation?.resume(throwing: AuthError.appleSignInFailed(error))
                appleSignInContinuation = nil
            }
        }
    }
    
    /// Handle Apple Sign In authorization failure or cancellation
    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        Task { @MainActor in
            // Check if user cancelled
            if let authError = error as? ASAuthorizationError,
               authError.code == .canceled {
                appleSignInContinuation?.resume(throwing: AuthError.appleSignInCancelled)
            } else {
                appleSignInContinuation?.resume(throwing: AuthError.appleSignInFailed(error))
            }
            appleSignInContinuation = nil
        }
    }
    
    // MARK: - Keychain Helpers
    
    /// Store value in Keychain
    private func storeInKeychain(key: String, value: String) {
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
    private func retrieveFromKeychain(key: String) -> String? {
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
    private func deleteFromKeychain(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
    
    // MARK: - Validation Helpers
    
    /// Validate email format
    /// - Parameter email: Email address to validate
    /// - Returns: true if valid email format
    private func isValidEmail(_ email: String) -> Bool {
        // RFC 5322 simplified email regex
        let emailRegex = #"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$"#
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    /// Validate password strength
    /// Requirements:
    /// - At least 8 characters
    /// - At least one uppercase letter
    /// - At least one lowercase letter
    /// - At least one number
    /// - At least one special character
    /// - Parameter password: Password to validate
    /// - Returns: true if password meets strength requirements
    private func isValidPassword(_ password: String) -> Bool {
        // Minimum 8 characters
        guard password.count >= 8 else { return false }
        
        // At least one uppercase letter
        let uppercaseRegex = ".*[A-Z]+.*"
        let uppercasePredicate = NSPredicate(format: "SELF MATCHES %@", uppercaseRegex)
        guard uppercasePredicate.evaluate(with: password) else { return false }
        
        // At least one lowercase letter
        let lowercaseRegex = ".*[a-z]+.*"
        let lowercasePredicate = NSPredicate(format: "SELF MATCHES %@", lowercaseRegex)
        guard lowercasePredicate.evaluate(with: password) else { return false }
        
        // At least one number
        let numberRegex = ".*[0-9]+.*"
        let numberPredicate = NSPredicate(format: "SELF MATCHES %@", numberRegex)
        guard numberPredicate.evaluate(with: password) else { return false }
        
        // At least one special character
        let specialCharRegex = ".*[!@#$%^&*(),.?\":{}|<>]+.*"
        let specialCharPredicate = NSPredicate(format: "SELF MATCHES %@", specialCharRegex)
        guard specialCharPredicate.evaluate(with: password) else { return false }
        
        return true
    }
    
    // MARK: - Error Types
    
    /// Authentication errors
    enum AuthError: LocalizedError {
        case invalidEmail
        case weakPassword
        case signUpFailed
        case invalidCredentials
        case userNotFound
        case emailAlreadyInUse
        case networkError(Error)
        case unknown(Error)
        
        // Apple Sign In errors
        case appleSignInInvalidCredential
        case appleSignInNoToken
        case appleSignInFailed(Error)
        case appleSignInCancelled
        case appleSignInNoCredential
        
        var errorDescription: String? {
            switch self {
            case .invalidEmail:
                return "Invalid email address. Please enter a valid email."
            case .weakPassword:
                return "Password must be at least 8 characters and include uppercase, lowercase, number, and special character."
            case .signUpFailed:
                return "Sign-up succeeded but no session was returned. Please try signing in."
            case .invalidCredentials:
                return "Invalid email or password. Please try again."
            case .userNotFound:
                return "No account found with this email address."
            case .emailAlreadyInUse:
                return "An account with this email already exists."
            case .networkError(let error):
                return "Network error: \(error.localizedDescription)"
            case .unknown(let error):
                return "Authentication failed: \(error.localizedDescription)"
                
            // Apple Sign In errors
            case .appleSignInInvalidCredential:
                return "Invalid Apple Sign In credential. Please try again."
            case .appleSignInNoToken:
                return "Failed to retrieve identity token from Apple. Please try again."
            case .appleSignInFailed(let error):
                return "Apple Sign In failed: \(error.localizedDescription)"
            case .appleSignInCancelled:
                return "Apple Sign In was cancelled."
            case .appleSignInNoCredential:
                return "No Apple Sign In credential found. Please sign in again."
            }
        }
    }
}

// MARK: - ASAuthorizationControllerDelegate Conformance

extension AuthService: ASAuthorizationControllerDelegate {}
