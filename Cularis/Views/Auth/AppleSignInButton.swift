import SwiftUI
import AuthenticationServices
import Supabase

/// Apple Sign In button using standard AuthenticationServices button
///
/// Provides:
/// - Standard Apple Sign In button UI (black or white style)
/// - Automatic handling of button press via AuthService
/// - Callbacks for success/failure
struct AppleSignInButton: View {
    
    // MARK: - Properties
    
    /// Button style (black or white)
    let style: SignInButtonStyle
    
    /// Callback when sign-in completes successfully
    let onSignInSuccess: (Session) -> Void
    
    /// Callback when sign-in fails
    let onSignInFailure: (Error) -> Void
    
    // MARK: - State
    
    @State private var isSigningIn = false
    
    // MARK: - Dependencies
    
    private let authService = AuthService.shared
    
    // MARK: - Initialization
    
    /// Initialize Apple Sign In button
    /// - Parameters:
    ///   - style: Button style (default: .black)
    ///   - onSignInSuccess: Callback when sign-in succeeds
    ///   - onSignInFailure: Callback when sign-in fails
    init(
        style: SignInButtonStyle = .black,
        onSignInSuccess: @escaping (Session) -> Void = { _ in },
        onSignInFailure: @escaping (Error) -> Void = { _ in }
    ) {
        self.style = style
        self.onSignInSuccess = onSignInSuccess
        self.onSignInFailure = onSignInFailure
    }
    
    // MARK: - Body
    
    var body: some View {
        Button {
            Task {
                await handleSignIn()
            }
        } label: {
            HStack {
                Image(systemName: "apple.logo")
                    .font(.system(size: 18, weight: .medium))
                Text("Sign in with Apple")
                    .font(.system(size: 17, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .foregroundColor(style == .black ? .white : .black)
            .background(style == .black ? Color.black : Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(style == .black ? Color.clear : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .disabled(isSigningIn)
        .opacity(isSigningIn ? 0.6 : 1.0)
    }
    
    // MARK: - Helpers
    
    /// Handle Apple Sign In via AuthService
    private func handleSignIn() async {
        isSigningIn = true
        defer { isSigningIn = false }
        
        do {
            // AuthService handles the full Apple Sign In flow
            // including ASAuthorizationController and Supabase token exchange
            let session = try await authService.signInWithApple()
            onSignInSuccess(session)
        } catch {
            onSignInFailure(error)
        }
    }
    
    // MARK: - Types
    
    enum SignInButtonStyle {
        case black
        case white
    }
}

// MARK: - Preview

#Preview("Apple Sign In Button - Black") {
    VStack(spacing: 20) {
        AppleSignInButton(
            style: .black,
            onSignInSuccess: { session in
                print("✅ Sign in succeeded: \(session.user.id)")
            },
            onSignInFailure: { error in
                print("❌ Sign in failed: \(error.localizedDescription)")
            }
        )
        .padding()
    }
}

#Preview("Apple Sign In Button - White") {
    VStack(spacing: 20) {
        AppleSignInButton(
            style: .white,
            onSignInSuccess: { session in
                print("✅ Sign in succeeded: \(session.user.id)")
            },
            onSignInFailure: { error in
                print("❌ Sign in failed: \(error.localizedDescription)")
            }
        )
        .padding()
    }
    .background(Color.gray.opacity(0.2))
}
