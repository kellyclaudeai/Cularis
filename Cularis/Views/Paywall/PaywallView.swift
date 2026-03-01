//
//  PaywallView.swift
//  Cularis
//
//  Paywall screen with 3-tier subscription display (Annual hero, Monthly, Weekly)
//  Story 7.3: Paywall UI with feature comparison and subscription tiers
//

import SwiftUI

/// Paywall screen displaying subscription tiers and Pro features
///
/// Features:
/// - 3 subscription tiers: Annual (hero), Monthly, Weekly
/// - Annual tier pre-selected with "Best Value" badge
/// - Pro feature comparison (Free vs Pro)
/// - "Start Pro" button (requires tier selection)
/// - "Restore Purchases" link
/// - Terms & Privacy links
/// - Editorial Warmth palette styling
///
/// Design per UX spec § 9: Annual $149/yr hero tier, Monthly $19.99/mo, Weekly $7.99/wk.
/// Pre-selects Annual tier by default. Purchase logic placeholder for Story 7.4 StoreKit integration.
struct PaywallView: View {
    
    // MARK: - Environment
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    
    @State private var selectedTier: SubscriptionTier = .annual
    @State private var isPressed: Bool = false
    @State private var hasAppeared: Bool = false
    @State private var isPurchasing: Bool = false
    
    // MARK: - Actions
    
    /// Action closure for subscription purchase (StoreKit integration in Story 7.4)
    var onSubscribe: (SubscriptionTier) -> Void
    
    /// Action closure for restore purchases
    var onRestorePurchases: () -> Void
    
    /// Action closure for continuing with free tier (soft gate)
    var onContinueFree: (() -> Void)?
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Background: Editorial Warmth cream
            Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Hero section
                    heroSection
                        .padding(.top, 48)
                        .padding(.bottom, 32)
                    
                    // Tier cards
                    tierCards
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    
                    // Subscribe button
                    subscribeButton
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                    
                    // Footer
                    footerSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                    
                    // Free tier option (if soft gate)
                    if let onContinueFree = onContinueFree {
                        continueWithFreeButton(action: onContinueFree)
                            .padding(.bottom, 16)
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.spring(duration: 0.4)) {
                hasAppeared = true
            }
        }
    }
    
    // MARK: - Hero Section
    
    /// Hero section with app icon, headline, subhead, and Pro benefits
    private var heroSection: some View {
        VStack(spacing: 20) {
            // App icon
            Image(systemName: "fork.knife.circle.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 80, height: 80)
                .foregroundStyle(
                    Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0) // Wine red primary
                )
            
            // Headline
            Text("Unlock Unlimited Restaurants")
                .font(.system(size: 24, weight: .bold, design: .default))
                .multilineTextAlignment(.center)
                .foregroundStyle(
                    Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0) // Warm black
                )
            
            // Subhead
            Text("Track unlimited restaurants and export in any format")
                .font(.system(size: 17, weight: .regular, design: .default))
                .multilineTextAlignment(.center)
                .foregroundStyle(
                    Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0) // Warm gray muted
                )
                .padding(.horizontal, 32)
            
            // Pro benefits
            benefitsList
                .padding(.top, 8)
        }
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Pro feature benefits list with checkmark icons
    private var benefitsList: some View {
        VStack(alignment: .leading, spacing: 16) {
            benefitRow(text: "Unlimited restaurant records")
            benefitRow(text: "All export formats (Markdown, CSV, PDF)")
            benefitRow(text: "Bulk operations (batch tag, batch status)")
            benefitRow(text: "Priority support")
        }
        .padding(.horizontal, 32)
    }
    
    /// Individual benefit row with checkmark icon
    private func benefitRow(text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // Checkmark icon
            Image(systemName: "checkmark.circle.fill")
                .resizable()
                .frame(width: 20, height: 20)
                .foregroundStyle(
                    Color(red: 0xC4 / 255.0, green: 0x97 / 255.0, blue: 0x3D / 255.0) // Warm gold accent
                )
            
            // Benefit text
            Text(text)
                .font(.system(size: 15, weight: .regular, design: .default))
                .foregroundStyle(
                    Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0) // Warm black
                )
                .fixedSize(horizontal: false, vertical: true)
        }
    }
    
    // MARK: - Tier Cards
    
    /// Three subscription tier cards: Annual (hero), Monthly, Weekly
    private var tierCards: some View {
        VStack(spacing: 12) {
            // Annual tier (hero, pre-selected)
            tierCard(
                tier: .annual,
                title: "Annual",
                price: "$149.99",
                subtext: "Just $12.50/month",
                badge: "Best Value"
            )
            
            // Monthly tier
            tierCard(
                tier: .monthly,
                title: "Monthly",
                price: "$19.99",
                subtext: "per month",
                badge: nil
            )
            
            // Weekly tier
            tierCard(
                tier: .weekly,
                title: "Weekly",
                price: "$7.99",
                subtext: "per week",
                badge: nil
            )
        }
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Individual tier card with selection state
    private func tierCard(
        tier: SubscriptionTier,
        title: String,
        price: String,
        subtext: String,
        badge: String?
    ) -> some View {
        Button(action: {
            // Selection haptic feedback
            let selection = UISelectionFeedbackGenerator()
            selection.selectionChanged()
            
            withAnimation(.spring(duration: 0.15)) {
                selectedTier = tier
            }
        }) {
            ZStack(alignment: .topTrailing) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        // Title
                        Text(title)
                            .font(.system(size: 17, weight: .semibold, design: .default))
                            .foregroundStyle(
                                Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                            )
                        
                        // Price
                        Text(price)
                            .font(.system(size: tier == .annual ? 28 : 20, weight: .bold, design: .default))
                            .foregroundStyle(
                                Color(red: 0x1A / 255.0, green: 0x12 / 255.0, blue: 0x08 / 255.0)
                            )
                        
                        // Subtext
                        Text(subtext)
                            .font(.system(size: 13, weight: .regular, design: .default))
                            .foregroundStyle(
                                Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                            )
                    }
                    
                    Spacer()
                    
                    // Checkmark (if selected)
                    if selectedTier == tier {
                        Image(systemName: "checkmark.circle.fill")
                            .resizable()
                            .frame(width: 24, height: 24)
                            .foregroundStyle(
                                Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
                            )
                    }
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            selectedTier == tier
                                ? Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
                                : Color(red: 0xE8 / 255.0, green: 0xDE / 255.0, blue: 0xD0 / 255.0),
                            lineWidth: selectedTier == tier ? 2 : 1
                        )
                )
                .scaleEffect(selectedTier == tier ? 1.02 : 1.0)
                
                // Badge (if present)
                if let badge = badge {
                    Text(badge)
                        .font(.system(size: 12, weight: .semibold, design: .default))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Color(red: 0xC4 / 255.0, green: 0x97 / 255.0, blue: 0x3D / 255.0) // Warm gold accent
                        )
                        .cornerRadius(8)
                        .offset(x: -8, y: -8)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Subscribe Button
    
    /// "Start Pro" button with loading state
    private var subscribeButton: some View {
        Button(action: {
            // Medium impact haptic
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            
            // Trigger purchase flow (StoreKit integration in Story 7.4)
            isPurchasing = true
            onSubscribe(selectedTier)
        }) {
            HStack {
                if isPurchasing {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                }
                
                Text(isPurchasing ? "Subscribing..." : "Start Pro")
                    .font(.system(size: 17, weight: .semibold, design: .default))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0) // Wine red primary
            )
            .cornerRadius(12)
            .opacity(isPurchasing ? 0.7 : 1.0)
        }
        .disabled(isPurchasing)
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(.spring(duration: 0.15), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPurchasing {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    // MARK: - Footer
    
    /// Footer with Restore Purchases, disclosure text, and legal links
    private var footerSection: some View {
        VStack(spacing: 12) {
            // Restore Purchases button
            Button(action: onRestorePurchases) {
                Text("Restore Purchases")
                    .font(.system(size: 15, weight: .regular, design: .default))
                    .foregroundStyle(
                        Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
                    )
            }
            
            // Disclosure text
            Text("Subscription auto-renews. Cancel anytime in Settings.")
                .font(.system(size: 12, weight: .regular, design: .default))
                .foregroundStyle(
                    Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                )
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
            
            // Legal links
            HStack(spacing: 8) {
                Link("Privacy Policy", destination: URL(string: "https://cularis.com/privacy")!)
                
                Text("·")
                
                Link("Terms of Use", destination: URL(string: "https://cularis.com/terms")!)
            }
            .font(.system(size: 12, weight: .regular, design: .default))
            .foregroundStyle(
                Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
            )
        }
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
    
    /// Continue with Free button (soft gate only)
    private func continueWithFreeButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("Continue with 50 restaurants")
                .font(.system(size: 15, weight: .regular, design: .default))
                .foregroundStyle(
                    Color(red: 0x8B / 255.0, green: 0x7B / 255.0, blue: 0x6A / 255.0)
                )
        }
        .opacity(hasAppeared ? 1.0 : 0.0)
    }
}

// MARK: - Supporting Types

/// Subscription tier enumeration
enum SubscriptionTier {
    case annual
    case monthly
    case weekly
    
    var displayName: String {
        switch self {
        case .annual: return "Annual"
        case .monthly: return "Monthly"
        case .weekly: return "Weekly"
        }
    }
    
    var price: String {
        switch self {
        case .annual: return "$149.99"
        case .monthly: return "$19.99"
        case .weekly: return "$7.99"
        }
    }
}

// MARK: - Preview

#Preview("Paywall - Hard Gate") {
    PaywallView(
        onSubscribe: { tier in
            print("Subscribe tapped: \(tier.displayName)")
        },
        onRestorePurchases: {
            print("Restore purchases tapped")
        },
        onContinueFree: nil
    )
}

#Preview("Paywall - Soft Gate") {
    PaywallView(
        onSubscribe: { tier in
            print("Subscribe tapped: \(tier.displayName)")
        },
        onRestorePurchases: {
            print("Restore purchases tapped")
        },
        onContinueFree: {
            print("Continue with free tapped")
        }
    )
}
