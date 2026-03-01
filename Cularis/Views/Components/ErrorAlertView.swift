//
//  ErrorAlertView.swift
//  Cularis
//
//  SwiftUI alert modifier for blocking errors
//  Shows user-friendly error messages with retry actions
//

import SwiftUI

// MARK: - View Modifier

/// View modifier for displaying error alerts
struct ErrorAlertModifier: ViewModifier {
    @Binding var error: AppError?
    var onRetry: ((AppError) -> Void)?
    
    func body(content: Content) -> some View {
        content
            .alert(
                error?.title ?? "Error",
                isPresented: Binding(
                    get: { error != nil },
                    set: { if !$0 { error = nil } }
                ),
                presenting: error
            ) { presentedError in
                alertActions(for: presentedError)
            } message: { presentedError in
                Text(presentedError.message)
            }
    }
    
    @ViewBuilder
    private func alertActions(for error: AppError) -> some View {
        // Retry button if applicable
        if error.canRetry, let onRetry = onRetry {
            Button("Retry") {
                onRetry(error)
            }
        }
        
        // Dismiss button
        Button(error.canRetry ? "Cancel" : "OK", role: .cancel) {
            self.error = nil
        }
    }
}

// MARK: - View Extension

extension View {
    /// Display an error alert with optional retry action
    ///
    /// - Parameters:
    ///   - error: Binding to optional AppError (dismissed when set to nil)
    ///   - onRetry: Optional closure called when user taps Retry button
    ///
    /// Example:
    /// ```swift
    /// @State private var error: AppError?
    ///
    /// SomeView()
    ///     .errorAlert(error: $error) { error in
    ///         // Retry the failed operation
    ///         Task {
    ///             await retryOperation()
    ///         }
    ///     }
    /// ```
    func errorAlert(
        error: Binding<AppError?>,
        onRetry: ((AppError) -> Void)? = nil
    ) -> some View {
        modifier(ErrorAlertModifier(error: error, onRetry: onRetry))
    }
}

// MARK: - Preview

#Preview("Network Error - No Connection") {
    PreviewContainer(
        error: .network(.noConnection),
        canRetry: true
    )
}

#Preview("Network Error - Timeout") {
    PreviewContainer(
        error: .network(.timeout),
        canRetry: true
    )
}

#Preview("Auth Error - Session Expired") {
    PreviewContainer(
        error: .auth(.sessionExpired),
        canRetry: false
    )
}

#Preview("Auth Error - Unauthorized") {
    PreviewContainer(
        error: .auth(.unauthorized),
        canRetry: false
    )
}

#Preview("Sync Error - Offline") {
    PreviewContainer(
        error: .sync(.offline),
        canRetry: true
    )
}

#Preview("General Error") {
    PreviewContainer(
        error: .general("Something unexpected happened"),
        canRetry: false
    )
}

// MARK: - Preview Helper

private struct PreviewContainer: View {
    @State private var error: AppError?
    let initialError: AppError
    let canRetry: Bool
    
    init(error: AppError, canRetry: Bool) {
        self.initialError = error
        self.canRetry = canRetry
        self._error = State(initialValue: error)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Error Alert Preview")
                .font(.title)
            
            Text("Error: \(initialError.title)")
                .font(.headline)
            
            Text(initialError.message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding()
            
            Button("Show Alert") {
                error = initialError
            }
            .buttonStyle(.borderedProminent)
            
            if canRetry {
                Text("✅ Can retry")
                    .font(.caption)
                    .foregroundStyle(.green)
            } else {
                Text("❌ Cannot retry")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding()
        .errorAlert(error: $error) { error in
            print("Retry tapped for error: \(error.title)")
        }
    }
}
