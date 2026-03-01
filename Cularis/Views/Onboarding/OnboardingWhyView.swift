//
//  OnboardingWhyView.swift
//  Cularis
//
//  Onboarding WHY screen: Value proposition for professional restaurant tracking
//  Story 7.1: First screen in 3-screen onboarding flow
//

import SwiftUI

/// First onboarding screen explaining the value proposition of Cularis
///
/// Features:
/// - Hero headline with value proposition
/// - 3 key benefits with icons
/// - "Continue" button to proceed to HOW screen
/// - "Skip" button to bypass onboarding
/// - Page indicator (1 of 3)
/// - Editorial Warmth palette styling
/// - Horizontal swipe pagination support (TabView integration)
///
/// Design per UX spec: Passes Stranger Test — clear what the app does,
/// who it's for, and what value it provides.
struct OnboardingWhyView: View {
    
    // MARK: - Environment
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    
    @State private var isPressed: Bool = false
    @State private var hasAppeared: Bool = false
    
    // MARK: - Actions
    
    /// Action closure to navigate to next onboarding screen (HOW)
    var onContinue: () -> Void
    
    /// Action closure to skip onboarding flow
    var onSkip: () -> Void
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Background: Editorial Warmth cream
            Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Skip button (top-right)
                HStack {
                    Spacer()
                    skipButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                Spacer()
                
                // Main content
                VStack(spacing: 32) {
                    // App icon
                    appIcon
                    
                    // Headline
                    headline
                    
                    // Benefits list
                    benefitsList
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
    
    /// App icon (120×120pt, fork-knife-notepad)
    private var appIcon: some View {
        Image(systemName: "fork.knife.circle.fill")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 120, height: 120)
            .foregroundStyle(
                Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0) // Wine red primary
            )
            .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Hero headline with value proposition
    private var headline: some View {
        Text("Your Professional Restaurant Research Corpus")
            .font(.system(size: 28, weight: .semibold, design: .default))
            .multilineTextAlignment(.center)
            .foregroundStyle(
                Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0) // Warm black
            )
            .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Three key benefits with bullet points
    private var benefitsList: some View {
        VStack(alignment: .leading, spacing: 16) {
            benefitRow(
                text: "Track 200+ restaurants with professional fields"
            )
            
            benefitRow(
                text: "Never lose where you heard about a spot"
            )
            
            benefitRow(
                text: "Export ready-to-publish lists in seconds"
            )
        }
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Individual benefit row with bullet point
    private func benefitRow(text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // Bullet point (using SF Symbol)
            Image(systemName: "circle.fill")
                .resizable()
                .frame(width: 8, height: 8)
                .foregroundStyle(
                    Color(red: 0xC4 / 255.0, green: 0x97 / 255.0, blue: 0x3D / 255.0) // Warm gold accent
                )
                .padding(.top, 6)
            
            // Benefit text
            Text(text)
                .font(.system(size: 17, weight: .regular, design: .default))
                .foregroundStyle(
                    Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0) // Warm gray muted
                )
                .fixedSize(horizontal: false, vertical: true)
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
            Text("Get Started")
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
    
    /// Page indicator (3 dots, first filled)
    private var pageIndicator: some View {
        HStack(spacing: 8) {
            // Page 1 (current) - filled
            Circle()
                .fill(
                    Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0) // Wine red primary
                )
                .frame(width: 8, height: 8)
            
            // Page 2 - unfilled
            Circle()
                .fill(
                    Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0) // Warm gray muted
                )
                .opacity(0.3)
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

#Preview("Onboarding WHY") {
    OnboardingWhyView(
        onContinue: {
            print("Continue tapped")
        },
        onSkip: {
            print("Skip tapped")
        }
    )
}
