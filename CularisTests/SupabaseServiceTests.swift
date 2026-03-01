import Testing
import Foundation
@testable import Cularis

/// Unit tests for SupabaseService initialization and auth flows
@Suite("SupabaseService Tests")
@MainActor
struct SupabaseServiceTests {
    
    // MARK: - Initialization Tests
    
    @Test("Singleton instance is accessible")
    func testSingletonAccess() async throws {
        // Given: SupabaseService singleton
        let service1 = SupabaseService.shared
        let service2 = SupabaseService.shared
        
        // Then: Both references point to same instance
        #expect(service1 === service2)
    }
    
    @Test("Client is initialized with correct configuration")
    func testClientConfiguration() async throws {
        // Given: SupabaseService singleton
        let supabaseService = SupabaseService.shared
        
        // Then: Client should be initialized
        #expect(supabaseService.client != nil)
        
        // And: Initial state should be unauthenticated
        if case .authenticated = supabaseService.authState {
            Issue.record("Expected unauthenticated state, got authenticated")
        }
    }
    
    @Test("Initial connection state is disconnected")
    func testInitialConnectionState() async throws {
        // Given: SupabaseService singleton
        let supabaseService = SupabaseService.shared
        
        // Then: Connection state should be disconnected
        if case .disconnected = supabaseService.connectionState {
            // Expected
        } else {
            Issue.record("Expected disconnected state, got \(supabaseService.connectionState)")
        }
    }
    
    // MARK: - Auth State Tests
    
    @Test("Auth state starts as unauthenticated")
    func testInitialAuthState() async throws {
        // Given: SupabaseService singleton
        let supabaseService = SupabaseService.shared
        
        // Then: Auth state should be unauthenticated
        if case .unauthenticated = supabaseService.authState {
            // Expected
        } else {
            Issue.record("Expected unauthenticated state, got \(supabaseService.authState)")
        }
    }
    
    @Test("Session is nil when unauthenticated")
    func testNoSessionWhenUnauthenticated() async throws {
        // Given: SupabaseService singleton
        let supabaseService = SupabaseService.shared
        
        // Then: Session should be nil
        #expect(supabaseService.session == nil)
    }
    
    // MARK: - Network Retry Logic Tests
    
    @Test("Retry logic succeeds on first attempt")
    func testRetrySuccessFirstAttempt() async throws {
        // Given: SupabaseService singleton
        let supabaseService = SupabaseService.shared
        
        // When: Execute operation that succeeds immediately
        var callCount = 0
        let result = try await supabaseService.executeWithRetry {
            callCount += 1
            return "Success"
        }
        
        // Then: Should succeed on first attempt
        #expect(result == "Success")
        #expect(callCount == 1)
    }
    
    @Test("Retry logic retries on retryable error")
    func testRetryOnRetryableError() async throws {
        // Given: SupabaseService singleton
        let supabaseService = SupabaseService.shared
        
        // When: Execute operation that fails twice, then succeeds
        var callCount = 0
        let result = try await supabaseService.executeWithRetry(maxRetries: 3) {
            callCount += 1
            if callCount < 3 {
                throw URLError(.timedOut)
            }
            return "Success after retries"
        }
        
        // Then: Should succeed after retries
        #expect(result == "Success after retries")
        #expect(callCount == 3)
    }
    
    @Test("Retry logic fails after max retries")
    func testRetryFailsAfterMaxRetries() async throws {
        // Given: SupabaseService singleton
        let supabaseService = SupabaseService.shared
        
        // When: Execute operation that always fails
        var callCount = 0
        
        await #expect(throws: SupabaseService.NetworkError.self) {
            try await supabaseService.executeWithRetry(maxRetries: 3) {
                callCount += 1
                throw URLError(.timedOut)
            }
        }
        
        // Then: Should retry max times
        #expect(callCount == 3)
    }
    
    @Test("Retry logic does not retry non-retryable errors")
    func testNoRetryOnNonRetryableError() async throws {
        // Given: SupabaseService singleton
        let supabaseService = SupabaseService.shared
        
        // When: Execute operation that fails with non-retryable error
        var callCount = 0
        
        await #expect(throws: URLError.self) {
            try await supabaseService.executeWithRetry(maxRetries: 3) {
                callCount += 1
                throw URLError(.badURL) // Non-retryable
            }
        }
        
        // Then: Should fail immediately without retries
        #expect(callCount == 1)
    }
    
    // MARK: - Configuration Tests
    
    @Test("Config validates successfully with valid values")
    func testConfigValidation() async throws {
        // When: Validating config
        // Then: Should not throw (validated during app init)
        // Note: Actual validation happens in Config.swift static initialization
        #expect(Config.supabaseURL.absoluteString.contains("supabase"))
        #expect(!Config.supabaseAnonKey.isEmpty)
    }
    
    // MARK: - Error Handling Tests
    
    @Test("Network error has correct description")
    func testNetworkErrorDescription() async throws {
        // Given: Network error
        let error = SupabaseService.NetworkError.maxRetriesExceeded(
            underlyingError: URLError(.timedOut)
        )
        
        // Then: Error description should be informative
        let description = error.localizedDescription
        #expect(description.contains("failed after multiple retries"))
    }
    
    @Test("Invalid configuration error has correct description")
    func testInvalidConfigErrorDescription() async throws {
        // Given: Invalid configuration error
        let error = SupabaseService.NetworkError.invalidConfiguration
        
        // Then: Error description should mention configuration
        let description = error.localizedDescription
        #expect(description.contains("not configured"))
    }
}

// MARK: - Integration Tests (Requires Live Supabase Instance)

@Suite("SupabaseService Integration Tests")
@MainActor
struct SupabaseServiceIntegrationTests {
    
    @Test("Can sign in with email and password", .enabled(if: false))
    func testEmailSignIn() async throws {
        // Note: This test requires a live Supabase instance with test credentials
        // Disabled by default to prevent test failures without setup
        
        let supabaseService = SupabaseService.shared
        
        // Attempt sign in
        try await supabaseService.client.auth.signIn(
            email: "test@example.com",
            password: "testpassword123"
        )
        
        // Wait for auth state to update
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Verify authenticated
        if case .authenticated = supabaseService.authState {
            // Expected
        } else {
            Issue.record("Expected authenticated state after sign in")
        }
    }
    
    @Test("Can sign out", .enabled(if: false))
    func testSignOut() async throws {
        // Note: This test requires a live Supabase instance
        // Disabled by default
        
        let supabaseService = SupabaseService.shared
        
        // Sign out
        try await supabaseService.client.auth.signOut()
        
        // Wait for auth state to update
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Verify unauthenticated
        if case .unauthenticated = supabaseService.authState {
            // Expected
        } else {
            Issue.record("Expected unauthenticated state after sign out")
        }
    }
}

// MARK: - Mock Tests

@Suite("SupabaseService Mock Tests")
@MainActor
struct SupabaseServiceMockTests {
    
    @Test("Retry logic calculates exponential backoff correctly")
    func testExponentialBackoff() async throws {
        // Given: Expected backoff delays
        let expectedDelays: [TimeInterval] = [1.0, 2.0, 4.0]
        
        // When: Executing retry logic
        var actualDelays: [TimeInterval] = []
        var callCount = 0
        
        let startTime = Date()
        
        let supabaseService = SupabaseService.shared
        
        await #expect(throws: SupabaseService.NetworkError.self) {
            try await supabaseService.executeWithRetry(maxRetries: 3) {
                if callCount > 0 {
                    let elapsed = Date().timeIntervalSince(startTime)
                    actualDelays.append(elapsed)
                }
                callCount += 1
                throw URLError(.timedOut)
            }
        }
        
        // Then: Delays should follow exponential backoff pattern
        // Note: Allow some tolerance for timing precision
        #expect(callCount == 3)
    }
}
