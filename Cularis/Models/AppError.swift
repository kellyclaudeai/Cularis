//
//  AppError.swift
//  Cularis
//
//  Centralized error type for all app errors
//  Provides user-friendly messages and retry capabilities
//

import Foundation

/// App-wide error type with user-friendly messages
enum AppError: Error, Identifiable, Equatable {
    case network(NetworkError)
    case auth(AuthError)
    case sync(SyncError)
    case general(String)
    
    // MARK: - Identifiable
    
    var id: String {
        switch self {
        case .network(let error):
            return "network_\(error.errorDescription ?? "unknown")"
        case .auth(let error):
            return "auth_\(error.errorDescription ?? "unknown")"
        case .sync(let error):
            return "sync_\(error.errorDescription ?? "unknown")"
        case .general(let message):
            return "general_\(message)"
        }
    }
    
    // MARK: - Equatable
    
    static func == (lhs: AppError, rhs: AppError) -> Bool {
        lhs.id == rhs.id
    }
    
    // MARK: - Error Types
    
    enum NetworkError: LocalizedError, Equatable {
        case noConnection
        case timeout
        case serverError
        case unknown(String)
        
        var errorDescription: String? {
            switch self {
            case .noConnection:
                return "No internet connection"
            case .timeout:
                return "Request timed out"
            case .serverError:
                return "Server error"
            case .unknown(let message):
                return message
            }
        }
    }
    
    enum AuthError: LocalizedError, Equatable {
        case unauthorized
        case sessionExpired
        case invalidCredentials
        case signInRequired
        case unknown(String)
        
        var errorDescription: String? {
            switch self {
            case .unauthorized:
                return "Unauthorized"
            case .sessionExpired:
                return "Session expired"
            case .invalidCredentials:
                return "Invalid credentials"
            case .signInRequired:
                return "Sign in required"
            case .unknown(let message):
                return message
            }
        }
    }
    
    enum SyncError: LocalizedError, Equatable {
        case uploadFailed
        case downloadFailed
        case conflictDetected
        case offline
        case unknown(String)
        
        var errorDescription: String? {
            switch self {
            case .uploadFailed:
                return "Upload failed"
            case .downloadFailed:
                return "Download failed"
            case .conflictDetected:
                return "Conflict detected"
            case .offline:
                return "Offline"
            case .unknown(let message):
                return message
            }
        }
    }
    
    // MARK: - User-Friendly Messages
    
    /// User-friendly title for display in alerts/banners
    var title: String {
        switch self {
        case .network:
            return "Connection Issue"
        case .auth:
            return "Authentication Required"
        case .sync:
            return "Sync Issue"
        case .general:
            return "Something Went Wrong"
        }
    }
    
    /// User-friendly message for display in alerts/banners
    var message: String {
        switch self {
        case .network(let error):
            return networkMessage(for: error)
        case .auth(let error):
            return authMessage(for: error)
        case .sync(let error):
            return syncMessage(for: error)
        case .general(let message):
            return message
        }
    }
    
    /// Whether this error type supports retry
    var canRetry: Bool {
        switch self {
        case .network(.noConnection), .network(.timeout):
            return true
        case .sync(.uploadFailed), .sync(.downloadFailed), .sync(.offline):
            return true
        case .auth(.sessionExpired):
            return false  // Requires re-authentication, not retry
        default:
            return false
        }
    }
    
    /// Whether this error is blocking (requires alert) or non-blocking (can use banner)
    var isBlocking: Bool {
        switch self {
        case .auth:
            return true  // Auth errors are always blocking
        case .network(.noConnection):
            return true  // No connection is blocking
        case .network(.serverError):
            return true  // Server errors are blocking
        case .sync(.offline):
            return false  // Offline sync is non-blocking (changes saved locally)
        case .general:
            return true  // Default to blocking for general errors
        default:
            return false  // Other errors can use banner
        }
    }
    
    // MARK: - Private Helpers
    
    private func networkMessage(for error: NetworkError) -> String {
        switch error {
        case .noConnection:
            return "Check your internet connection and try again"
        case .timeout:
            return "The request took too long. Please try again"
        case .serverError:
            return "We're having trouble connecting to our servers. Please try again later"
        case .unknown(let message):
            return message
        }
    }
    
    private func authMessage(for error: AuthError) -> String {
        switch error {
        case .unauthorized, .sessionExpired:
            return "Please sign in again"
        case .invalidCredentials:
            return "Your email or password is incorrect. Please try again"
        case .signInRequired:
            return "You need to sign in to continue"
        case .unknown(let message):
            return message
        }
    }
    
    private func syncMessage(for error: SyncError) -> String {
        switch error {
        case .uploadFailed:
            return "Couldn't sync your changes. They're saved locally and will sync when back online"
        case .downloadFailed:
            return "Couldn't download latest data. Please try again"
        case .conflictDetected:
            return "We detected conflicting changes. Your local changes have been preserved"
        case .offline:
            return "Changes will sync when back online"
        case .unknown(let message):
            return message
        }
    }
}

// MARK: - Error Conversion Helpers

extension AppError {
    /// Convert from SupabaseService.NetworkError
    static func from(_ error: SupabaseService.NetworkError) -> AppError {
        switch error {
        case .maxRetriesExceeded(let underlying):
            if let urlError = underlying as? URLError {
                switch urlError.code {
                case .notConnectedToInternet:
                    return .network(.noConnection)
                case .timedOut:
                    return .network(.timeout)
                default:
                    return .network(.unknown(urlError.localizedDescription))
                }
            }
            return .network(.unknown("Network request failed after multiple retries"))
        case .invalidConfiguration:
            return .general("App configuration error. Please contact support")
        }
    }
    
    /// Convert from AuthService.AuthError
    static func from(_ error: AuthService.AuthError) -> AppError {
        switch error {
        case .invalidEmail, .weakPassword, .invalidCredentials:
            return .auth(.invalidCredentials)
        case .userNotFound, .emailAlreadyInUse:
            return .auth(.unknown(error.localizedDescription ?? "Authentication failed"))
        case .signUpFailed:
            return .auth(.unknown("Sign up failed. Please try again"))
        case .networkError(let underlying):
            return .network(.unknown(underlying.localizedDescription))
        case .appleSignInInvalidCredential, .appleSignInNoToken, .appleSignInFailed:
            return .auth(.unknown("Apple Sign In failed. Please try again"))
        case .appleSignInCancelled:
            return .auth(.unknown("Apple Sign In was cancelled"))
        case .appleSignInNoCredential:
            return .auth(.signInRequired)
        case .unknown(let underlying):
            return .auth(.unknown(underlying.localizedDescription))
        }
    }
    
    /// Convert from SyncService.SyncError
    static func from(_ error: Cularis.SyncError) -> AppError {
        switch error {
        case .notAuthenticated:
            return .auth(.signInRequired)
        case .networkFailure(let underlying):
            return .network(.unknown(underlying.localizedDescription))
        case .partialFailure:
            return .sync(.uploadFailed)
        case .invalidModelContext:
            return .general("Database error. Please restart the app")
        case .supabaseError(let underlying):
            return .network(.unknown(underlying.localizedDescription))
        }
    }
    
    /// Convert from any Error
    static func from(_ error: Error) -> AppError {
        // Try to convert specific error types
        if let supabaseError = error as? SupabaseService.NetworkError {
            return .from(supabaseError)
        }
        if let authError = error as? AuthService.AuthError {
            return .from(authError)
        }
        if let syncError = error as? Cularis.SyncError {
            return .from(syncError)
        }
        
        // Check for URLError
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet:
                return .network(.noConnection)
            case .timedOut:
                return .network(.timeout)
            default:
                return .network(.unknown(urlError.localizedDescription))
            }
        }
        
        // Default to general error
        return .general(error.localizedDescription)
    }
}
