//
//  ErrorBannerView.swift
//  Cularis
//
//  Non-blocking error banner component
//  Displays at top of screen with dismiss and optional retry actions
//

import SwiftUI

// MARK: - Banner View

/// Error banner component for non-blocking errors
struct ErrorBannerView: View {
    let error: AppError
    let onRetry: (() -> Void)?
    let onDismiss: () -> Void
    
    @State private var isVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        HStack(spacing: 12) {
            // Error icon
            Image(systemName: iconName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(iconColor)
            
            // Error message
            VStack(alignment: .leading, spacing: 2) {
                Text(error.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text(error.message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Actions
            HStack(spacing: 8) {
                // Retry button (if applicable)
                if error.canRetry, let onRetry = onRetry {
                    Button {
                        HapticFeedback.selection()
                        onRetry()
                    } label: {
                        Text("Retry")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.blue)
                    }
                }
                
                // Dismiss button
                Button {
                    HapticFeedback.selection()
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .offset(y: isVisible ? 0 : -100)
        .opacity(isVisible ? 1 : 0)
        .onAppear {
            if reduceMotion {
                isVisible = true
            } else {
                withAnimation(.spring(duration: 0.4)) {
                    isVisible = true
                }
            }
            
            // Auto-dismiss after 5 seconds (unless it's an error that requires action)
            if !error.canRetry {
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    dismiss()
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(error.title): \(error.message)")
        .accessibilityAction(named: "Dismiss") {
            dismiss()
        }
    }
    
    // MARK: - Helpers
    
    private var iconName: String {
        switch error {
        case .network:
            return "wifi.slash"
        case .auth:
            return "person.crop.circle.badge.exclamationmark"
        case .sync:
            return "arrow.triangle.2.circlepath"
        case .general:
            return "exclamationmark.triangle"
        }
    }
    
    private var iconColor: Color {
        switch error {
        case .network:
            return .orange
        case .auth:
            return .red
        case .sync:
            return .blue
        case .general:
            return .red
        }
    }
    
    private var backgroundColor: Color {
        Color(uiColor: .systemBackground)
    }
    
    private func dismiss() {
        if reduceMotion {
            isVisible = false
            onDismiss()
        } else {
            withAnimation(.spring(duration: 0.3)) {
                isVisible = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                onDismiss()
            }
        }
    }
}

// MARK: - View Modifier

/// View modifier for displaying error banners
struct ErrorBannerModifier: ViewModifier {
    @Binding var error: AppError?
    var onRetry: ((AppError) -> Void)?
    
    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            
            if let error = error {
                ErrorBannerView(
                    error: error,
                    onRetry: onRetry.map { retry in
                        { retry(error) }
                    },
                    onDismiss: {
                        self.error = nil
                    }
                )
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(999)
            }
        }
    }
}

// MARK: - View Extension

extension View {
    /// Display an error banner with optional retry action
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
    ///     .errorBanner(error: $error) { error in
    ///         // Retry the failed operation
    ///         Task {
    ///             await retryOperation()
    ///         }
    ///     }
    /// ```
    func errorBanner(
        error: Binding<AppError?>,
        onRetry: ((AppError) -> Void)? = nil
    ) -> some View {
        modifier(ErrorBannerModifier(error: error, onRetry: onRetry))
    }
}

// MARK: - Haptic Feedback Helper

private struct HapticFeedback {
    static func selection() {
        #if os(iOS)
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
        #endif
    }
}

// MARK: - Preview

#Preview("Network Error - Timeout") {
    PreviewContainer(error: .network(.timeout))
}

#Preview("Sync Error - Offline") {
    PreviewContainer(error: .sync(.offline))
}

#Preview("Sync Error - Upload Failed") {
    PreviewContainer(error: .sync(.uploadFailed))
}

#Preview("Network Error - Server Error") {
    PreviewContainer(error: .network(.serverError))
}

#Preview("General Error") {
    PreviewContainer(error: .general("Something went wrong. Please try again"))
}

// MARK: - Preview Helper

private struct PreviewContainer: View {
    @State private var error: AppError?
    let initialError: AppError
    
    init(error: AppError) {
        self.initialError = error
        self._error = State(initialValue: error)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Error Banner Preview")
                    .font(.title)
                
                Text("Error: \(initialError.title)")
                    .font(.headline)
                
                Text(initialError.message)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Button("Show Banner") {
                    error = initialError
                }
                .buttonStyle(.borderedProminent)
                
                if initialError.canRetry {
                    Text("✅ Can retry")
                        .font(.caption)
                        .foregroundStyle(.green)
                } else {
                    Text("❌ Cannot retry")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Banner Demo")
            .errorBanner(error: $error) { error in
                print("Retry tapped for error: \(error.title)")
                // Simulate retry success
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.error = nil
                }
            }
        }
    }
}
