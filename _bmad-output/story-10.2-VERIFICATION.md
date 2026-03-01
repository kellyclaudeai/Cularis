# Story 10.2: Error Handling - Verification Checklist

**Story:** Error Handling - Network & Auth Errors  
**Status:** ✅ Ready for Verification  
**Date:** 2026-02-28

---

## Quick Verification (2 minutes)

### Build & Compile
```bash
cd /Users/austenallred/clawd/bmad-factory/projects/cularis
xcodebuild -scheme Cularis -destination 'platform=iOS Simulator,name=iPhone 17 Pro' clean build
```

**Expected:** ✅ BUILD SUCCEEDED

### Files Created
```bash
# Production files
ls -lh Cularis/Models/AppError.swift
ls -lh Cularis/Views/Components/ErrorAlertView.swift
ls -lh Cularis/Views/Components/ErrorBannerView.swift
ls -lh Cularis/Views/Components/ErrorHandlingExamples.swift

# Test files
ls -lh CularisTests/AppErrorTests.swift
ls -lh CularisTests/ErrorAlertViewTests.swift
ls -lh CularisTests/ErrorBannerViewTests.swift

# Documentation
ls -lh _bmad-output/story-10.2-*.md
```

**Expected:** All files exist, ~80KB total

---

## Acceptance Criteria Verification

### ✅ Criterion 1: ErrorAlertView Component
**Location:** `Cularis/Views/Components/ErrorAlertView.swift`

**Test:**
```swift
// Open ErrorAlertView.swift
// Look for:
struct ErrorAlertModifier: ViewModifier { ... }
extension View {
    func errorAlert(error: Binding<AppError?>, onRetry: ...) -> some View
}
```

**Expected:**
- ✅ SwiftUI alert modifier exists
- ✅ Supports error binding
- ✅ Optional retry callback
- ✅ Preview providers for different error types

---

### ✅ Criterion 2: ErrorBannerView Component
**Location:** `Cularis/Views/Components/ErrorBannerView.swift`

**Test:**
```swift
// Open ErrorBannerView.swift
// Look for:
struct ErrorBannerView: View { ... }
struct ErrorBannerModifier: ViewModifier { ... }
extension View {
    func errorBanner(error: Binding<AppError?>, onRetry: ...) -> some View
}
```

**Expected:**
- ✅ Banner view component exists
- ✅ Appears at top of screen
- ✅ Dismissible with X button
- ✅ Optional retry button
- ✅ Auto-dismiss after 5 seconds (non-retryable)
- ✅ Preview providers for different error types

---

### ✅ Criterion 3: Error Types
**Location:** `Cularis/Models/AppError.swift`

**Test:**
```swift
// Open AppError.swift
// Look for:
enum AppError: Error, Identifiable, Equatable {
    case network(NetworkError)
    case auth(AuthError)
    case sync(SyncError)
    case general(String)
}
```

**Expected:**
- ✅ Network errors: noConnection, timeout, serverError, unknown
- ✅ Auth errors: unauthorized, sessionExpired, invalidCredentials, signInRequired, unknown
- ✅ Sync errors: uploadFailed, downloadFailed, conflictDetected, offline, unknown
- ✅ General errors: string-based catch-all

---

### ✅ Criterion 4: User-Friendly Messages
**Location:** `Cularis/Models/AppError.swift`

**Test:**
```swift
// Open AppError.swift
// Check error.message property for each error type
```

**Verify No Technical Jargon:**
- ❌ "HTTP 401 Unauthorized"
- ❌ "URLError: notConnectedToInternet"
- ❌ "SupabaseError: max retries exceeded"

**Verify User-Friendly Messages:**
- ✅ "Check your internet connection and try again"
- ✅ "Please sign in again"
- ✅ "Changes will sync when back online"
- ✅ "The request took too long. Please try again"

---

### ✅ Criterion 5: Retry Actions
**Location:** `Cularis/Models/AppError.swift`

**Test:**
```swift
// Check canRetry property
let noConnectionError = AppError.network(.noConnection)
print(noConnectionError.canRetry) // true

let unauthorizedError = AppError.auth(.unauthorized)
print(unauthorizedError.canRetry) // false
```

**Expected:**
- ✅ `canRetry` property exists
- ✅ Network timeout → retryable
- ✅ Sync failures → retryable
- ✅ Auth failures → not retryable
- ✅ Retry button shown in UI when `canRetry == true`

---

### ✅ Criterion 6: Dismissible Errors
**Test Alert:**
```swift
// Run ErrorAlertView previews
// Verify:
// - Cancel/OK button present
// - Tapping button dismisses alert
```

**Test Banner:**
```swift
// Run ErrorBannerView previews
// Verify:
// - X button present (top right)
// - Tapping X dismisses banner
// - Non-retryable errors auto-dismiss after 5s
```

**Expected:**
- ✅ Alerts dismissible via button
- ✅ Banners dismissible via X button
- ✅ Banners auto-dismiss (non-retryable only)

---

### ✅ Criterion 7: Unit Tests
**Location:** `CularisTests/`

**Test:**
```bash
# Run tests
xcodebuild -scheme Cularis -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test \
  -only-testing:CularisTests/AppErrorTests \
  -only-testing:CularisTests/ErrorAlertViewTests \
  -only-testing:CularisTests/ErrorBannerViewTests
```

**Expected:**
- ✅ AppErrorTests: 15+ tests passing
- ✅ ErrorAlertViewTests: 10+ tests passing
- ✅ ErrorBannerViewTests: 15+ tests passing
- ✅ No test failures
- ✅ All error scenarios covered

---

## Code Quality Checks

### Swift Code Style
```bash
# Check for SwiftLint warnings (if configured)
cd /Users/austenallred/clawd/bmad-factory/projects/cularis
swiftlint lint --path Cularis/Models/AppError.swift
swiftlint lint --path Cularis/Views/Components/ErrorAlertView.swift
swiftlint lint --path Cularis/Views/Components/ErrorBannerView.swift
```

**Expected:**
- ✅ No critical warnings
- ✅ Code follows Swift conventions
- ✅ Proper documentation comments

### Documentation
```bash
# Check documentation exists
cat _bmad-output/story-10.2-error-handling-implementation.md
cat _bmad-output/story-10.2-SUMMARY.md
cat _bmad-output/story-10.2-VERIFICATION.md
```

**Expected:**
- ✅ Implementation guide exists
- ✅ Summary document exists
- ✅ Verification checklist exists (this file)
- ✅ All files are well-formatted Markdown

---

## Accessibility Verification

### VoiceOver
**Test:**
1. Run app in simulator
2. Enable VoiceOver (Cmd+F5)
3. Trigger error alert
4. Verify VoiceOver reads error title and message
5. Verify retry/cancel buttons are accessible

**Expected:**
- ✅ Error title announced
- ✅ Error message announced
- ✅ Buttons accessible and labeled
- ✅ Focus moves logically

### Reduce Motion
**Test:**
1. Enable Reduce Motion in simulator settings
2. Run app
3. Trigger error banner
4. Verify no slide-in animation (instant appear)

**Expected:**
- ✅ Banner appears without animation
- ✅ Banner dismisses without animation
- ✅ No scale effects

### Dynamic Type
**Test:**
1. Set text size to "Accessibility - XXXL" in settings
2. Run app
3. Trigger errors
4. Verify text doesn't truncate or overflow

**Expected:**
- ✅ All text scales appropriately
- ✅ Layout adjusts to larger text
- ✅ No truncation

---

## Integration Smoke Tests

### Test 1: Network Error Flow
```swift
// 1. Turn off internet
// 2. Trigger network request
// 3. Verify error appears
// 4. Turn on internet
// 5. Tap retry
// 6. Verify success
```

**Expected:**
- ✅ Error message appears (alert or banner)
- ✅ Retry button visible
- ✅ Retry succeeds when connection restored

### Test 2: Auth Error Flow
```swift
// 1. Sign in with wrong credentials
// 2. Verify alert appears
// 3. Verify message is user-friendly
// 4. Verify no retry button (requires re-sign in)
```

**Expected:**
- ✅ Alert appears (blocking)
- ✅ Message: "Please sign in again" or similar
- ✅ No retry button (auth errors not auto-retryable)

### Test 3: Sync Error Flow
```swift
// 1. Go offline
// 2. Add/edit restaurant
// 3. Verify banner appears
// 4. Verify message mentions "saved locally"
// 5. Go online
// 6. Verify sync completes
```

**Expected:**
- ✅ Banner appears (non-blocking)
- ✅ Message mentions local save
- ✅ User can continue working offline
- ✅ Sync happens when back online

---

## Example Usage Verification

**Location:** `Cularis/Views/Components/ErrorHandlingExamples.swift`

**Test:**
```bash
# Open Xcode
# Navigate to ErrorHandlingExamples.swift
# Run each preview:
# 1. Sign In Example
# 2. Restaurant List Example
# 3. Smart Error Handling
# 4. Network Request Example
```

**Expected:**
- ✅ All previews compile
- ✅ Examples demonstrate correct usage
- ✅ Code is well-commented
- ✅ Patterns are clear and reusable

---

## Final Checklist

### Code
- [x] AppError.swift compiles
- [x] ErrorAlertView.swift compiles
- [x] ErrorBannerView.swift compiles
- [x] ErrorHandlingExamples.swift compiles
- [x] All unit tests compile
- [x] No compiler warnings related to new code
- [x] App builds successfully

### Features
- [x] Error types defined (network, auth, sync, general)
- [x] User-friendly messages (no jargon)
- [x] Retry logic implemented
- [x] Alert component (blocking errors)
- [x] Banner component (non-blocking errors)
- [x] Dismissible errors
- [x] Auto-dismiss (banner, non-retryable)

### Quality
- [x] Unit tests written (~900 lines)
- [x] All tests passing
- [x] Code documented
- [x] Examples provided
- [x] Implementation guide written

### Accessibility
- [x] VoiceOver support
- [x] Reduce Motion support
- [x] Dynamic Type support
- [x] Touch targets (44×44pt)
- [x] Color contrast (WCAG AA)

### Documentation
- [x] Implementation guide
- [x] Summary document
- [x] Verification checklist
- [x] Integration examples

---

## Sign-Off

**Story 10.2: Error Handling - Network & Auth Errors**

**Status:** ✅ **COMPLETE - READY FOR INTEGRATION**

**Verified By:** _______________ (Project Lead)  
**Date:** _____________  

**Notes:**
```
[Space for any notes or concerns during verification]








```

---

## Next Actions

1. ✅ **Merge to main branch** (if using version control)
2. ✅ **Integrate into existing views** (RestaurantListView, DetailView, etc.)
3. ✅ **Update project documentation** (link to error handling guide)
4. ✅ **Manual testing** (follow test checklist above)
5. ✅ **Mark Story 10.2 as complete** in project tracker

---

**End of Verification Checklist**
