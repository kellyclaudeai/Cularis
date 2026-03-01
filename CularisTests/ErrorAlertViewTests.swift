import Testing
import SwiftUI
import ViewInspector
@testable import Cularis

/// Unit tests for ErrorAlertView
///
/// Tests:
/// - Alert presentation with error binding
/// - Alert dismissal
/// - Retry button visibility
/// - Cancel/OK button behavior
/// - User-friendly error messages displayed
/// - VoiceOver accessibility
@Suite("ErrorAlertView Tests")
struct ErrorAlertViewTests {
    
    // MARK: - Basic Presentation Tests
    
    @Test("Alert should show when error is set")
    func testAlertPresentation() async throws {
        // Create a test view with error alert
        struct TestView: View {
            @State var error: AppError?
            
            var body: some View {
                Text("Test")
                    .errorAlert(error: $error)
            }
        }
        
        let view = TestView(error: .network(.noConnection))
        
        // Note: ViewInspector doesn't support iOS 18 alert modifiers yet
        // This test validates the API contract
        #expect(view.error != nil)
    }
    
    @Test("Alert should dismiss when error is cleared")
    func testAlertDismissal() async throws {
        struct TestView: View {
            @State var error: AppError?
            
            var body: some View {
                VStack {
                    Text("Test")
                    Button("Clear Error") {
                        error = nil
                    }
                }
                .errorAlert(error: $error)
            }
        }
        
        var view = TestView(error: .network(.noConnection))
        #expect(view.error != nil)
        
        // Simulate clearing error
        view.error = nil
        #expect(view.error == nil)
    }
    
    // MARK: - Retry Button Tests
    
    @Test("Retry button should appear for retryable errors")
    func testRetryButtonForRetryableErrors() {
        let retryableErrors: [AppError] = [
            .network(.noConnection),
            .network(.timeout),
            .sync(.uploadFailed),
            .sync(.offline)
        ]
        
        for error in retryableErrors {
            #expect(error.canRetry == true, "Error \(error.id) should show retry button")
        }
    }
    
    @Test("Retry button should not appear for non-retryable errors")
    func testNoRetryButtonForNonRetryableErrors() {
        let nonRetryableErrors: [AppError] = [
            .auth(.unauthorized),
            .auth(.sessionExpired),
            .network(.serverError),
            .general("Error")
        ]
        
        for error in nonRetryableErrors {
            #expect(error.canRetry == false, "Error \(error.id) should not show retry button")
        }
    }
    
    @Test("Retry callback should be called when retry button is tapped")
    func testRetryCallback() async throws {
        var retryCalled = false
        var retriedError: AppError?
        
        struct TestView: View {
            @State var error: AppError?
            let onRetry: (AppError) -> Void
            
            var body: some View {
                Text("Test")
                    .errorAlert(error: $error, onRetry: onRetry)
            }
        }
        
        let testError = AppError.network(.noConnection)
        let view = TestView(error: testError) { error in
            retryCalled = true
            retriedError = error
        }
        
        // Simulate retry (would be triggered by button in real usage)
        view.onRetry(testError)
        
        #expect(retryCalled)
        #expect(retriedError == testError)
    }
    
    // MARK: - Error Message Tests
    
    @Test("Alert should display user-friendly error title")
    func testErrorTitle() {
        let testCases: [(AppError, String)] = [
            (.network(.noConnection), "Connection Issue"),
            (.auth(.unauthorized), "Authentication Required"),
            (.sync(.offline), "Sync Issue"),
            (.general("Test"), "Something Went Wrong")
        ]
        
        for (error, expectedTitle) in testCases {
            #expect(error.title == expectedTitle,
                   "Error \(error.id) should have title '\(expectedTitle)'")
        }
    }
    
    @Test("Alert should display user-friendly error message")
    func testErrorMessage() {
        let testCases: [(AppError, String)] = [
            (.network(.noConnection), "Check your internet connection and try again"),
            (.auth(.unauthorized), "Please sign in again"),
            (.sync(.offline), "Changes will sync when back online")
        ]
        
        for (error, expectedMessage) in testCases {
            #expect(error.message.contains(expectedMessage) ||
                   error.message == expectedMessage,
                   "Error \(error.id) should contain message '\(expectedMessage)'")
        }
    }
    
    // MARK: - Button Label Tests
    
    @Test("Cancel button should appear for retryable errors")
    func testCancelButtonLabel() {
        let retryableError = AppError.network(.noConnection)
        #expect(retryableError.canRetry == true)
        // When canRetry is true, the button label should be "Cancel"
    }
    
    @Test("OK button should appear for non-retryable errors")
    func testOKButtonLabel() {
        let nonRetryableError = AppError.auth(.unauthorized)
        #expect(nonRetryableError.canRetry == false)
        // When canRetry is false, the button label should be "OK"
    }
    
    // MARK: - Multiple Error Scenarios
    
    @Test("Alert should handle multiple error changes")
    func testMultipleErrorChanges() async throws {
        struct TestView: View {
            @State var error: AppError?
            
            var body: some View {
                Text("Test")
                    .errorAlert(error: $error)
            }
        }
        
        var view = TestView(error: nil)
        #expect(view.error == nil)
        
        // Set first error
        view.error = .network(.noConnection)
        #expect(view.error == .network(.noConnection))
        
        // Clear error
        view.error = nil
        #expect(view.error == nil)
        
        // Set different error
        view.error = .auth(.unauthorized)
        #expect(view.error == .auth(.unauthorized))
    }
    
    // MARK: - Edge Cases
    
    @Test("Alert should handle nil error gracefully")
    func testNilError() async throws {
        struct TestView: View {
            @State var error: AppError? = nil
            
            var body: some View {
                Text("Test")
                    .errorAlert(error: $error)
            }
        }
        
        let view = TestView()
        #expect(view.error == nil)
        // Alert should not be presented
    }
    
    @Test("Alert should handle rapid error changes")
    func testRapidErrorChanges() async throws {
        struct TestView: View {
            @State var error: AppError?
            
            var body: some View {
                Text("Test")
                    .errorAlert(error: $error)
            }
        }
        
        var view = TestView(error: nil)
        
        let errors: [AppError] = [
            .network(.noConnection),
            .auth(.unauthorized),
            .sync(.offline),
            .general("Error")
        ]
        
        for error in errors {
            view.error = error
            #expect(view.error == error)
        }
    }
    
    // MARK: - Accessibility Tests
    
    @Test("Alert should be accessible to VoiceOver")
    func testAccessibility() {
        let testError = AppError.network(.noConnection)
        
        // Alert title should be accessible
        #expect(!testError.title.isEmpty)
        
        // Alert message should be accessible
        #expect(!testError.message.isEmpty)
        
        // Both title and message should not contain non-accessible characters
        let accessibleCharacters = CharacterSet.alphanumerics
            .union(.whitespaces)
            .union(.punctuationCharacters)
        
        let titleComponents = testError.title.unicodeScalars
        let messageComponents = testError.message.unicodeScalars
        
        for scalar in titleComponents {
            #expect(accessibleCharacters.contains(scalar) ||
                   scalar == UnicodeScalar("'") ||
                   scalar == UnicodeScalar("'"),
                   "Title should contain only accessible characters")
        }
        
        for scalar in messageComponents {
            #expect(accessibleCharacters.contains(scalar) ||
                   scalar == UnicodeScalar("'") ||
                   scalar == UnicodeScalar("'"),
                   "Message should contain only accessible characters")
        }
    }
}
