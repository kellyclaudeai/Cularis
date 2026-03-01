# Apple Sign In Implementation

## Overview

This directory contains the Apple Sign In authentication implementation for Cularis, including:

- **AppleSignInButton.swift**: SwiftUI button component for Apple Sign In
- Integration with **AuthService.swift** for authentication flow
- Supabase Auth integration for backend session management

## Components

### AppleSignInButton

A reusable SwiftUI button component that provides Apple Sign In functionality.

**Features:**
- Standard Apple button UI (black or white style)
- Automatic sign-in flow handling
- Success/failure callbacks
- Disabled state during sign-in process

**Usage:**

```swift
AppleSignInButton(
    style: .black,
    onSignInSuccess: { session in
        // Handle successful sign-in
        print("User signed in: \(session.user.id)")
    },
    onSignInFailure: { error in
        // Handle sign-in error
        print("Sign in failed: \(error.localizedDescription)")
    }
)
```

### AuthService Apple Sign In Methods

The `AuthService` class provides three methods for Apple Sign In:

#### 1. `signInWithApple() async throws -> Session`

Initiates the Apple Sign In flow using `ASAuthorizationController`.

**Flow:**
1. Creates `ASAuthorizationAppleIDProvider`
2. Requests authorization with scopes: `.fullName`, `.email`
3. Handles user authorization via delegate callbacks
4. Exchanges Apple ID token with Supabase
5. Stores user identifier in Keychain for re-auth
6. Returns Supabase session

**Usage:**

```swift
do {
    let session = try await AuthService.shared.signInWithApple()
    print("Signed in: \(session.user.email ?? "No email")")
} catch {
    print("Error: \(error.localizedDescription)")
}
```

#### 2. `hasAppleSignInCredential() async -> Bool`

Checks if a valid Apple Sign In credential exists in Keychain.

**Usage:**

```swift
let hasCredential = await AuthService.shared.hasAppleSignInCredential()
if hasCredential {
    // Can attempt silent re-auth
}
```

#### 3. `signInWithAppleSilent() async throws -> Session`

Performs silent re-authentication using stored Apple credential.

**Usage:**

```swift
do {
    let session = try await AuthService.shared.signInWithAppleSilent()
    print("Silent sign-in successful")
} catch {
    // Fallback to interactive sign-in
}
```

## Authentication Flow

### Interactive Sign-In Flow

1. User taps "Sign in with Apple" button
2. `AppleSignInButton` calls `AuthService.signInWithApple()`
3. `AuthService` creates `ASAuthorizationAppleIDProvider` and request
4. iOS presents native Apple Sign In sheet
5. User authenticates with Face ID / Touch ID / passcode
6. iOS returns `ASAuthorizationAppleIDCredential`
7. `AuthService` extracts `identityToken` from credential
8. `AuthService` calls Supabase `auth.signInWithIdToken(provider: .apple, idToken:)`
9. Supabase validates token and creates session
10. `AuthService` stores Apple user identifier in Keychain
11. Session returned to caller

### Silent Re-Authentication Flow

1. App checks `hasAppleSignInCredential()` on launch
2. If credential exists, call `signInWithAppleSilent()`
3. `AuthService` retrieves user identifier from Keychain
4. Creates authorization request with stored user ID
5. iOS validates credential state
6. If valid, returns credential without user interaction
7. Exchange token with Supabase
8. Return session

### Error Handling

The implementation handles the following error cases:

- **User Cancellation**: `.appleSignInCancelled`
- **Invalid Credential**: `.appleSignInInvalidCredential`
- **Missing Token**: `.appleSignInNoToken`
- **Authorization Failure**: `.appleSignInFailed(Error)`
- **No Stored Credential**: `.appleSignInNoCredential`

All errors include user-friendly localized descriptions.

## Keychain Storage

Apple user identifiers are stored in Keychain for seamless re-authentication:

**Key**: `com.kellyclaudeai.cularis.appleUserIdentifier`

**Accessibility**: `kSecAttrAccessibleWhenUnlocked` (data protected when device locked)

## Supabase Integration

Apple Sign In integrates with Supabase Auth via the `signInWithIdToken` API:

```swift
let session = try await supabaseService.client.auth.signInWithIdToken(
    credentials: .init(
        provider: .apple,
        idToken: identityToken
    )
)
```

### Backend Configuration

Supabase Apple Sign In must be configured in the Supabase dashboard:

1. Navigate to **Authentication > Providers**
2. Enable **Apple** provider
3. Configure Apple credentials:
   - **Service ID** (from Apple Developer Portal)
   - **Client ID** (Bundle ID or Services ID)
   - **Team ID** (Apple Developer Team)
   - **Key ID** (Sign in with Apple key)
   - **Private Key** (.p8 file content)

See `SUPABASE_SETUP.md` for detailed setup instructions.

## iOS Configuration

### Capabilities

Enable "Sign in with Apple" capability in Xcode:

1. Select project target
2. Go to "Signing & Capabilities"
3. Click "+ Capability"
4. Add "Sign in with Apple"

### Apple Developer Portal

Configure Sign in with Apple in Apple Developer Portal:

1. Create App ID with "Sign in with Apple" capability
2. Create Services ID for web authentication (optional)
3. Generate Sign in with Apple key (.p8 file)
4. Configure return URLs (Supabase auth callback)

### Info.plist

No additional Info.plist entries required for Apple Sign In.

## Testing

### Unit Tests

Apple Sign In unit tests are located in `CularisTests/AuthServiceTests.swift`:

- Error message validation
- Keychain integration
- Delegate conformance
- Silent sign-in without credential

**Run Tests:**

```bash
xcodebuild test -scheme Cularis -destination 'platform=iOS Simulator,name=iPhone 15'
```

### Manual Testing

1. Run app on physical device (Apple Sign In doesn't work well in Simulator)
2. Tap "Sign in with Apple" button
3. Authenticate with Face ID / Touch ID
4. Verify successful sign-in
5. Force-quit and relaunch app
6. Verify silent re-authentication works

### Test Accounts

Apple Sign In uses real Apple ID accounts. For testing:

- Use personal Apple ID on development device
- Use TestFlight with internal testers
- "Hide My Email" feature can generate relay emails

## Architecture Decisions

### Why ASAuthorizationController?

- **Native Integration**: Apple's official framework for Sign in with Apple
- **Security**: Handles biometric authentication and credential management
- **User Trust**: Familiar Apple UI increases user confidence
- **Future-Proof**: Apple maintains and updates the framework

### Why Keychain for Credential Storage?

- **Security**: Encrypted storage protected by device passcode
- **Persistence**: Survives app uninstall/reinstall (if enabled)
- **Platform Standard**: iOS best practice for sensitive data
- **Accessibility Control**: Fine-grained access control options

### Why Supabase signInWithIdToken?

- **Server-Side Validation**: Supabase validates Apple ID token with Apple servers
- **Unified Auth State**: Consistent authentication across email and Apple Sign In
- **Session Management**: Automatic token refresh and expiration handling
- **RLS Integration**: User ID from session enforces Row-Level Security

## Security Considerations

1. **Token Validation**: Apple ID tokens are validated server-side by Supabase
2. **HTTPS Only**: All authentication requests use HTTPS
3. **Token Expiration**: Supabase automatically handles token refresh
4. **Keychain Protection**: User identifiers encrypted when device locked
5. **No Password Storage**: Apple manages authentication, no passwords in app
6. **Revocation**: Users can revoke app access via Apple ID settings

## Common Issues

### Issue: "Sign in with Apple not working in Simulator"

**Solution**: Test on a physical device. Simulator has limited Apple Sign In support.

### Issue: "Invalid client credentials"

**Solution**: Verify Supabase Apple provider configuration matches Apple Developer Portal settings.

### Issue: "User identifier not found in Keychain"

**Solution**: User may have cleared app data or revoked access. Fall back to interactive sign-in.

### Issue: "Token validation failed"

**Solution**: Check that Apple Developer credentials in Supabase are current and valid.

## Future Enhancements

Potential improvements for future iterations:

1. **Account Linking**: Allow users to link Apple Sign In to existing email accounts
2. **Profile Sync**: Sync name/email from Apple to user profile
3. **Family Sharing**: Support for Apple Family Sharing accounts
4. **Privacy Labels**: Update App Store privacy labels for Apple Sign In data usage
5. **Analytics**: Track Apple Sign In adoption rate vs email sign-in

## References

- [Apple Sign in with Apple Documentation](https://developer.apple.com/documentation/sign_in_with_apple)
- [Supabase Apple Sign In Guide](https://supabase.com/docs/guides/auth/social-login/auth-apple)
- [ASAuthorizationController Reference](https://developer.apple.com/documentation/authenticationservices/asauthorizationcontroller)
- [Human Interface Guidelines - Sign in with Apple](https://developer.apple.com/design/human-interface-guidelines/sign-in-with-apple)

---

**Implementation Date**: 2026-02-28  
**Story**: 1.6 - Apple Sign In Authentication  
**Status**: ✅ Complete
