import Testing
import Foundation
@testable import Cularis

/// Unit tests for AppError
///
/// Tests:
/// - Error type identification
/// - User-friendly messages
/// - Retry capability detection
/// - Blocking vs non-blocking classification
/// - Error conversion from service errors
/// - Equatable conformance
@Suite("AppError Tests")
struct AppErrorTests {
    
    // MARK: - Error Type Tests
    
    @Test("Network error should have correct title and message")
    func testNetworkErrorMessages() {
        let noConnectionError = AppError.network(.noConnection)
        #expect(noConnectionError.title == "Connection Issue")
        #expect(noConnectionError.message == "Check your internet connection and try again")
        #expect(noConnectionError.canRetry == true)
        #expect(noConnectionError.isBlocking == true)
        
        let timeoutError = AppError.network(.timeout)
        #expect(timeoutError.title == "Connection Issue")
        #expect(timeoutError.message == "The request took too long. Please try again")
        #expect(timeoutError.canRetry == true)
        #expect(timeoutError.isBlocking == false)
        
        let serverError = AppError.network(.serverError)
        #expect(serverError.title == "Connection Issue")
        #expect(serverError.message == "We're having trouble connecting to our servers. Please try again later")
        #expect(serverError.canRetry == false)
        #expect(serverError.isBlocking == true)
    }
    
    @Test("Auth error should have correct title and message")
    func testAuthErrorMessages() {
        let unauthorizedError = AppError.auth(.unauthorized)
        #expect(unauthorizedError.title == "Authentication Required")
        #expect(unauthorizedError.message == "Please sign in again")
        #expect(unauthorizedError.canRetry == false)
        #expect(unauthorizedError.isBlocking == true)
        
        let sessionExpiredError = AppError.auth(.sessionExpired)
        #expect(sessionExpiredError.title == "Authentication Required")
        #expect(sessionExpiredError.message == "Please sign in again")
        #expect(sessionExpiredError.canRetry == false)
        #expect(sessionExpiredError.isBlocking == true)
        
        let invalidCredentialsError = AppError.auth(.invalidCredentials)
        #expect(invalidCredentialsError.title == "Authentication Required")
        #expect(invalidCredentialsError.message == "Your email or password is incorrect. Please try again")
        #expect(invalidCredentialsError.canRetry == false)
        #expect(invalidCredentialsError.isBlocking == true)
    }
    
    @Test("Sync error should have correct title and message")
    func testSyncErrorMessages() {
        let uploadFailedError = AppError.sync(.uploadFailed)
        #expect(uploadFailedError.title == "Sync Issue")
        #expect(uploadFailedError.message == "Couldn't sync your changes. They're saved locally and will sync when back online")
        #expect(uploadFailedError.canRetry == true)
        #expect(uploadFailedError.isBlocking == false)
        
        let downloadFailedError = AppError.sync(.downloadFailed)
        #expect(downloadFailedError.title == "Sync Issue")
        #expect(downloadFailedError.message == "Couldn't download latest data. Please try again")
        #expect(downloadFailedError.canRetry == true)
        #expect(downloadFailedError.isBlocking == false)
        
        let offlineError = AppError.sync(.offline)
        #expect(offlineError.title == "Sync Issue")
        #expect(offlineError.message == "Changes will sync when back online")
        #expect(offlineError.canRetry == true)
        #expect(offlineError.isBlocking == false)
    }
    
    @Test("General error should have correct title and message")
    func testGeneralErrorMessages() {
        let generalError = AppError.general("Something went wrong")
        #expect(generalError.title == "Something Went Wrong")
        #expect(generalError.message == "Something went wrong")
        #expect(generalError.canRetry == false)
        #expect(generalError.isBlocking == true)
    }
    
    // MARK: - Retry Capability Tests
    
    @Test("Retryable errors should be correctly identified")
    func testRetryableErrors() {
        let retryableErrors: [AppError] = [
            .network(.noConnection),
            .network(.timeout),
            .sync(.uploadFailed),
            .sync(.downloadFailed),
            .sync(.offline)
        ]
        
        for error in retryableErrors {
            #expect(error.canRetry == true, "Error \(error.id) should be retryable")
        }
    }
    
    @Test("Non-retryable errors should be correctly identified")
    func testNonRetryableErrors() {
        let nonRetryableErrors: [AppError] = [
            .network(.serverError),
            .auth(.unauthorized),
            .auth(.sessionExpired),
            .auth(.invalidCredentials),
            .sync(.conflictDetected),
            .general("Error")
        ]
        
        for error in nonRetryableErrors {
            #expect(error.canRetry == false, "Error \(error.id) should not be retryable")
        }
    }
    
    // MARK: - Blocking vs Non-blocking Tests
    
    @Test("Blocking errors should be correctly identified")
    func testBlockingErrors() {
        let blockingErrors: [AppError] = [
            .network(.noConnection),
            .network(.serverError),
            .auth(.unauthorized),
            .auth(.sessionExpired),
            .general("Error")
        ]
        
        for error in blockingErrors {
            #expect(error.isBlocking == true, "Error \(error.id) should be blocking")
        }
    }
    
    @Test("Non-blocking errors should be correctly identified")
    func testNonBlockingErrors() {
        let nonBlockingErrors: [AppError] = [
            .network(.timeout),
            .sync(.uploadFailed),
            .sync(.downloadFailed),
            .sync(.offline),
            .sync(.conflictDetected)
        ]
        
        for error in nonBlockingErrors {
            #expect(error.isBlocking == false, "Error \(error.id) should be non-blocking")
        }
    }
    
    // MARK: - Error Conversion Tests
    
    @Test("SupabaseService.NetworkError should convert correctly")
    func testSupabaseNetworkErrorConversion() {
        let maxRetriesError = SupabaseService.NetworkError.maxRetriesExceeded(underlyingError: nil)
        let appError = AppError.from(maxRetriesError)
        
        switch appError {
        case .network:
            // Expected
            break
        default:
            Issue.record("Expected network error, got \(appError)")
        }
        
        let invalidConfigError = SupabaseService.NetworkError.invalidConfiguration
        let appError2 = AppError.from(invalidConfigError)
        
        switch appError2 {
        case .general(let message):
            #expect(message.contains("configuration"))
        default:
            Issue.record("Expected general error, got \(appError2)")
        }
    }
    
    @Test("AuthService.AuthError should convert correctly")
    func testAuthServiceErrorConversion() {
        let invalidEmailError = AuthService.AuthError.invalidEmail
        let appError = AppError.from(invalidEmailError)
        
        switch appError {
        case .auth(.invalidCredentials):
            // Expected
            break
        default:
            Issue.record("Expected auth error with invalid credentials, got \(appError)")
        }
        
        let weakPasswordError = AuthService.AuthError.weakPassword
        let appError2 = AppError.from(weakPasswordError)
        
        switch appError2 {
        case .auth(.invalidCredentials):
            // Expected
            break
        default:
            Issue.record("Expected auth error with invalid credentials, got \(appError2)")
        }
    }
    
    @Test("SyncService.SyncError should convert correctly")
    func testSyncServiceErrorConversion() {
        let notAuthenticatedError = Cularis.SyncError.notAuthenticated
        let appError = AppError.from(notAuthenticatedError)
        
        switch appError {
        case .auth(.signInRequired):
            // Expected
            break
        default:
            Issue.record("Expected auth error, got \(appError)")
        }
        
        let invalidContextError = Cularis.SyncError.invalidModelContext
        let appError2 = AppError.from(invalidContextError)
        
        switch appError2 {
        case .general(let message):
            #expect(message.contains("Database"))
        default:
            Issue.record("Expected general error, got \(appError2)")
        }
    }
    
    @Test("URLError should convert correctly")
    func testURLErrorConversion() {
        let notConnectedError = URLError(.notConnectedToInternet)
        let appError = AppError.from(notConnectedError)
        
        switch appError {
        case .network(.noConnection):
            // Expected
            break
        default:
            Issue.record("Expected network no connection error, got \(appError)")
        }
        
        let timeoutError = URLError(.timedOut)
        let appError2 = AppError.from(timeoutError)
        
        switch appError2 {
        case .network(.timeout):
            // Expected
            break
        default:
            Issue.record("Expected network timeout error, got \(appError2)")
        }
    }
    
    // MARK: - Equatable Tests
    
    @Test("Same errors should be equal")
    func testErrorEquality() {
        let error1 = AppError.network(.noConnection)
        let error2 = AppError.network(.noConnection)
        
        #expect(error1 == error2)
        
        let error3 = AppError.auth(.unauthorized)
        let error4 = AppError.auth(.unauthorized)
        
        #expect(error3 == error4)
    }
    
    @Test("Different errors should not be equal")
    func testErrorInequality() {
        let error1 = AppError.network(.noConnection)
        let error2 = AppError.network(.timeout)
        
        #expect(error1 != error2)
        
        let error3 = AppError.auth(.unauthorized)
        let error4 = AppError.sync(.offline)
        
        #expect(error3 != error4)
    }
    
    // MARK: - Identifiable Tests
    
    @Test("Errors should have unique IDs")
    func testErrorIdentifiability() {
        let errors: [AppError] = [
            .network(.noConnection),
            .network(.timeout),
            .auth(.unauthorized),
            .auth(.sessionExpired),
            .sync(.uploadFailed),
            .sync(.offline),
            .general("Error 1"),
            .general("Error 2")
        ]
        
        var ids = Set<String>()
        for error in errors {
            #expect(!ids.contains(error.id), "Error ID '\(error.id)' should be unique")
            ids.insert(error.id)
        }
    }
    
    // MARK: - Message Quality Tests
    
    @Test("Error messages should not contain technical jargon")
    func testUserFriendlyMessages() {
        let errors: [AppError] = [
            .network(.noConnection),
            .network(.timeout),
            .network(.serverError),
            .auth(.unauthorized),
            .auth(.sessionExpired),
            .auth(.invalidCredentials),
            .sync(.uploadFailed),
            .sync(.downloadFailed),
            .sync(.offline)
        ]
        
        let technicalTerms = ["HTTP", "API", "500", "401", "403", "exception", "stack", "null"]
        
        for error in errors {
            let message = error.message.lowercased()
            for term in technicalTerms {
                #expect(!message.contains(term.lowercased()),
                       "Error message '\(error.message)' should not contain technical term '\(term)'")
            }
        }
    }
    
    @Test("Error messages should be actionable")
    func testActionableMessages() {
        // Network errors should suggest checking connection
        let noConnectionError = AppError.network(.noConnection)
        #expect(noConnectionError.message.contains("connection"))
        #expect(noConnectionError.message.contains("try again"))
        
        // Auth errors should suggest signing in
        let unauthorizedError = AppError.auth(.unauthorized)
        #expect(unauthorizedError.message.contains("sign in"))
        
        // Sync errors should mention offline behavior
        let offlineError = AppError.sync(.offline)
        #expect(offlineError.message.contains("online"))
    }
}
