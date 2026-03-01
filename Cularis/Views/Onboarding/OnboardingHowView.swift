//
//  OnboardingHowView.swift
//  Cularis
//
//  Onboarding HOW screen: Three-step action model for using Cularis
//  Story 7.2: Second screen in 3-screen onboarding flow
//

import SwiftUI

/// Second onboarding screen explaining the 1-2-3 action model
///
/// Features:
/// - Headline: "Three Steps to Professional Restaurant Management"
/// - 3 numbered steps with icons and descriptions
/// - "Continue" button to proceed to Paywall (page 3)
/// - "Back" button (top-left) to return to WHY screen
/// - Page indicator (2 of 3 dots filled)
/// - Editorial Warmth palette styling
/// - Horizontal swipe pagination support (TabView integration)
///
/// Design per UX spec: Passes Action-Result test — each step describes
/// what the user DOES and what they GET.
struct OnboardingHowView: View {
    
    // MARK: - Environment
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    
    @State private var isPressed: Bool = false
    @State private var hasAppeared: Bool = false
    
    // MARK: - Actions
    
    /// Action closure to navigate to next onboarding screen (Paywall)
    var onContinue: () -> Void
    
    /// Action closure to go back to previous screen (WHY)
    var onBack: () -> Void
    
    /// Action closure to skip onboarding flow
    var onSkip: () -> Void
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Background: Editorial Warmth cream
            Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top navigation bar (Back and Skip)
                HStack {
                    backButton
                    Spacer()
                    skipButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                Spacer()
                
                // Main content
                VStack(spacing: 40) {
                    // Headline
                    headline
                    
                    // 3 steps
                    stepsList
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // CTA Button
                continueButton
                    .padding(.horizontal, 32)
                    .padding(.bottom, 24)
                
                // Page indicator
                pageIndicator
                    .padding(.bottom, 8)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                hasAppeared = true
            }
        }
    }
    
    // MARK: - Components
    
    /// Hero headline
    private var headline: some View {
        Text("Three Steps to Professional Restaurant Management")
            .font(.system(size: 22, weight: .semibold, design: .default))
            .multilineTextAlignment(.center)
            .foregroundStyle(
                Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0) // Warm black
            )
            .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Three numbered steps with icons and descriptions
    private var stepsList: some View {
        VStack(spacing: 32) {
            stepRow(
                number: 1,
                icon: "square.and.pencil",
                action: "Save restaurants",
                detail: "Add cuisine, status, source, and notes"
            )
            
            stepRow(
                number: 2,
                icon: "line.3.horizontal.decrease.circle",
                action: "Filter & search",
                detail: "Find by coverage status, cuisine, or who recommended it"
            )
            
            stepRow(
                number: 3,
                icon: "square.and.arrow.up",
                action: "Export to publish",
                detail: "Markdown for newsletters, CSV for spreadsheets, PDF for print"
            )
        }
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Individual step row with number badge, icon, action, and detail
    private func stepRow(number: Int, icon: String, action: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            // Number badge (36pt circle)
            ZStack {
                Circle()
                    .fill(
                        Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0) // Wine red primary
                    )
                    .frame(width: 36, height: 36)
                
                Text("\(number)")
                    .font(.system(size: 17, weight: .semibold, design: .default))
                    .foregroundColor(.white)
            }
            
            // Icon
            Image(systemName: icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 24, height: 24)
                .foregroundStyle(
                    Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0) // Wine red primary
                )
                .symbolRenderingMode(.hierarchical)
                .padding(.top, 6)
            
            // Action and detail text
            VStack(alignment: .leading, spacing: 4) {
                Text(action)
                    .font(.system(size: 17, weight: .semibold, design: .default))
                    .foregroundStyle(
                        Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0) // Warm black
                    )
                
                Text(detail)
                    .font(.system(size: 15, weight: .regular, design: .default))
                    .foregroundStyle(
                        Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0) // Warm gray muted
                    )
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
    
    /// Continue button with scale animation and haptic feedback
    private var continueButton: some View {
        Button(action: {
            // Haptic feedback (medium impact)
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            
            // Navigate to next screen
            onContinue()
        }) {
            Text("Continue")
                .font(.system(size: 17, weight: .semibold, design: .default))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0) // Wine red primary
                )
                .cornerRadius(12)
        }
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(.spring(duration: 0.15), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    isPressed = true
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Back button (top-left corner)
    private var backButton: some View {
        Button(action: onBack) {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .semibold))
                Text("Back")
                    .font(.system(size: 15, weight: .regular, design: .default))
            }
            .foregroundStyle(
                Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0) // Warm gray muted
            )
        }
    }
    
    /// Skip button (top-right corner)
    private var skipButton: some View {
        Button(action: onSkip) {
            Text("Skip")
                .font(.system(size: 15, weight: .regular, design: .default))
                .foregroundStyle(
                    Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0) // Warm gray muted
                )
        }
    }
    
    /// Page indicator (3 dots, second filled)
    private var pageIndicator: some View {
        HStack(spacing: 8) {
            // Page 1 - unfilled
            Circle()
                .fill(
                    Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0) // Warm gray muted
                )
                .opacity(0.3)
                .frame(width: 8, height: 8)
            
            // Page 2 (current) - filled
            Circle()
                .fill(
                    Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0) // Wine red primary
                )
                .frame(width: 8, height: 8)
            
            // Page 3 - unfilled
            Circle()
                .fill(
                    Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0) // Warm gray muted
                )
                .opacity(0.3)
                .frame(width: 8, height: 8)
        }
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
}

// MARK: - Preview

#Preview("Onboarding HOW") {
    OnboardingHowView(
        onContinue: {
            print("Continue tapped")
        },
        onBack: {
            print("Back tapped")
        },
        onSkip: {
            print("Skip tapped")
        }
    )
}
