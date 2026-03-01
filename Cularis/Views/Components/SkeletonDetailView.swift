//
//  SkeletonDetailView.swift
//  Cularis
//
//  SwiftUI skeleton loading component for restaurant detail view
//

import SwiftUI

/// Skeleton placeholder for restaurant detail view with shimmer animation
///
/// Displays:
/// - Hero section placeholder (icon)
/// - Skeleton cards matching RestaurantDetailView layout:
///   - Basic info (cuisine chips, location)
///   - Coverage status
///   - Source attribution
///   - Editorial notes
///   - Tags
///   - Metadata
/// - Animated shimmer effect across all cards
///
/// Usage:
/// ```swift
/// if isLoading {
///     SkeletonDetailView()
/// }
/// ```
struct SkeletonDetailView: View {
    
    // MARK: - Animation State
    
    /// Controls shimmer animation phase
    @State private var shimmerPhase: CGFloat = 0
    
    // MARK: - Body
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Hero section
                heroSection
                
                // Detail cards
                VStack(spacing: 16) {
                    basicInfoCard
                    coverageCard
                    sourceCard
                    notesCard
                    tagsCard
                    metadataCard
                }
                .padding(.horizontal)
                
                // Delete button placeholder
                deleteButtonPlaceholder
                    .padding(.horizontal)
                    .padding(.bottom, 32)
            }
            .padding(.top, 16)
        }
        .background(backgroundColor)
        .navigationTitle("Loading...")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                HStack(spacing: 12) {
                    Image(systemName: "pencil")
                        .foregroundStyle(.secondary.opacity(0.3))
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(.secondary.opacity(0.3))
                }
            }
        }
        .onAppear {
            startShimmerAnimation()
        }
    }
    
    // MARK: - Hero Section
    
    private var heroSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(shimmerGradient)
                .symbolRenderingMode(.hierarchical)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
    
    // MARK: - Basic Info Card
    
    private var basicInfoCard: some View {
        SkeletonCardContainer {
            VStack(alignment: .leading, spacing: 12) {
                // Cuisine chips placeholder
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(shimmerGradient)
                        .frame(width: 70, height: 24)
                    
                    RoundedRectangle(cornerRadius: 16)
                        .fill(shimmerGradient)
                        .frame(width: 85, height: 24)
                }
                
                // Location placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(shimmerGradient)
                    .frame(width: 180, height: 20)
            }
        }
    }
    
    // MARK: - Coverage Card
    
    private var coverageCard: some View {
        SkeletonCardContainer {
            HStack(spacing: 12) {
                Circle()
                    .fill(shimmerGradient)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 4) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 100, height: 14)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 80, height: 16)
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Source Card
    
    private var sourceCard: some View {
        SkeletonCardContainer {
            HStack(spacing: 12) {
                Circle()
                    .fill(shimmerGradient)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 4) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 90, height: 16)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 120, height: 14)
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Notes Card
    
    private var notesCard: some View {
        SkeletonCardContainer {
            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(shimmerGradient)
                    .frame(width: 90, height: 14)
                
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(height: 16)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(height: 16)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 200, height: 16)
                }
            }
        }
    }
    
    // MARK: - Tags Card
    
    private var tagsCard: some View {
        SkeletonCardContainer {
            VStack(alignment: .leading, spacing: 12) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(shimmerGradient)
                    .frame(width: 40, height: 14)
                
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(shimmerGradient)
                        .frame(width: 80, height: 24)
                    
                    RoundedRectangle(cornerRadius: 16)
                        .fill(shimmerGradient)
                        .frame(width: 90, height: 24)
                    
                    RoundedRectangle(cornerRadius: 16)
                        .fill(shimmerGradient)
                        .frame(width: 75, height: 24)
                }
            }
        }
    }
    
    // MARK: - Metadata Card
    
    private var metadataCard: some View {
        SkeletonCardContainer {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 80, height: 14)
                    Spacer()
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 100, height: 14)
                }
                
                HStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 90, height: 14)
                    Spacer()
                    RoundedRectangle(cornerRadius: 4)
                        .fill(shimmerGradient)
                        .frame(width: 100, height: 14)
                }
            }
        }
    }
    
    // MARK: - Delete Button Placeholder
    
    private var deleteButtonPlaceholder: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(shimmerGradient)
            .frame(height: 50)
    }
    
    // MARK: - Shimmer Gradient
    
    /// Shimmer gradient: surface color with opacity overlay that sweeps across
    private var shimmerGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(stops: [
                .init(color: surfaceColor.opacity(0.3), location: 0),
                .init(color: surfaceColor.opacity(0.5), location: shimmerPhase - 0.2),
                .init(color: surfaceColor.opacity(0.7), location: shimmerPhase),
                .init(color: surfaceColor.opacity(0.5), location: shimmerPhase + 0.2),
                .init(color: surfaceColor.opacity(0.3), location: 1)
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    // MARK: - Animation
    
    /// Starts repeating shimmer animation
    private func startShimmerAnimation() {
        withAnimation(
            .easeInOut(duration: 1.5)
            .repeatForever(autoreverses: false)
        ) {
            shimmerPhase = 1.0
        }
    }
    
    // MARK: - Design System Colors
    
    private var backgroundColor: Color {
        Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0)
    }
    
    private var surfaceColor: Color {
        Color(red: 0xFF / 255.0, green: 0xFF / 255.0, blue: 0xFF / 255.0)
    }
}

// MARK: - Skeleton Card Container

/// Reusable skeleton card container matching CardContainer from RestaurantDetailView
private struct SkeletonCardContainer<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Preview

#Preview("Skeleton Detail View") {
    NavigationStack {
        SkeletonDetailView()
    }
}

#Preview("Skeleton Detail View - Dark Mode") {
    NavigationStack {
        SkeletonDetailView()
    }
    .preferredColorScheme(.dark)
}

#Preview("Skeleton Detail View - With Toolbar Actions") {
    NavigationStack {
        SkeletonDetailView()
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 12) {
                        Button {} label: {
                            Image(systemName: "pencil")
                        }
                        .disabled(true)
                        
                        Button {} label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .disabled(true)
                    }
                }
            }
    }
}
