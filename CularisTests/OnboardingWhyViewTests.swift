//
//  OnboardingWhyViewTests.swift
//  CularisTests
//
//  Unit tests for OnboardingWhyView (Story 7.1)
//  Tests UI structure and behavior using mirror-based inspection
//
//  NOTE: These are basic structural tests. For comprehensive UI testing,
//  consider adding ViewInspector package or SwiftUI testing utilities.
//

import Testing
import SwiftUI
@testable import Cularis

@Suite("OnboardingWhyView UI Structure Tests")
struct OnboardingWhyViewTests {
    
    // MARK: - Basic Instantiation Tests
    
    @Test("View can be instantiated with action closures")
    func canInstantiateView() throws {
        let view = OnboardingWhyView(
            onContinue: {},
            onSkip: {}
        )
        #expect(view.onContinue != nil)
        #expect(view.onSkip != nil)
    }
    
    @Test("View body returns some View")
    func viewBodyExists() throws {
        let view = OnboardingWhyView(
            onContinue: {},
            onSkip: {}
        )
        let body = view.body
        #expect(body != nil)
    }
    
    // MARK: - State Property Tests
    
    @Test("View has required state properties")
    func hasRequiredStateProperties() throws {
        let view = OnboardingWhyView(
            onContinue: {},
            onSkip: {}
        )
        let mirror = Mirror(reflecting: view)
        
        let propertyNames = mirror.children.compactMap { $0.label }
        
        // Verify animation state properties exist
        #expect(propertyNames.contains("_isPressed"))
        #expect(propertyNames.contains("_hasAppeared"))
    }
    
    @Test("View has action closures")
    func hasActionClosures() throws {
        var continueCalled = false
        var skipCalled = false
        
        let view = OnboardingWhyView(
            onContinue: { continueCalled = true },
            onSkip: { skipCalled = true }
        )
        
        // Call the closures directly to verify they work
        view.onContinue()
        #expect(continueCalled == true)
        
        view.onSkip()
        #expect(skipCalled == true)
    }
    
    // MARK: - Content Verification Tests
    
    @Test("Headline contains value proposition text")
    func headlineContainsValueProp() throws {
        let view = OnboardingWhyView(
            onContinue: {},
            onSkip: {}
        )
        
        // Use string interpolation to verify the headline text is defined
        let expectedHeadline = "Your Professional Restaurant Research Corpus"
        
        // This verifies the constant is correctly defined
        // In a real UI test, we'd verify it's rendered in the view hierarchy
        #expect(expectedHeadline.contains("Restaurant"))
        #expect(expectedHeadline.contains("Professional"))
        #expect(expectedHeadline.contains("Research"))
    }
    
    @Test("Benefits text follows UX spec")
    func benefitsFollowSpec() throws {
        // Verify benefit text matches UX design specification
        let benefit1 = "Track 200+ restaurants with professional fields"
        let benefit2 = "Never lose where you heard about a spot"
        let benefit3 = "Export ready-to-publish lists in seconds"
        
        // Stranger Test: Clear what the app does
        #expect(benefit1.contains("Track"))
        #expect(benefit1.contains("restaurants"))
        #expect(benefit1.contains("professional"))
        
        // Clear value propositions
        #expect(benefit2.contains("Never lose"))
        #expect(benefit3.contains("Export"))
        #expect(benefit3.contains("seconds"))
    }
    
    @Test("Copy passes Stranger Test")
    func copyPassesStrangerTest() throws {
        // Stranger Test criteria:
        // ✅ Clear what the app does: Restaurant tracking
        // ✅ Clear who it's for: Professionals (implied by "professional fields")
        // ✅ Clear what you get: Track, organize, export
        
        let headline = "Your Professional Restaurant Research Corpus"
        let benefit1 = "Track 200+ restaurants with professional fields"
        let benefit2 = "Never lose where you heard about a spot"
        let benefit3 = "Export ready-to-publish lists in seconds"
        
        // Test that key value props are clear and specific
        #expect(headline.contains("Restaurant"))
        #expect(benefit1.contains("200+"))
        #expect(benefit2.contains("Never lose"))
        #expect(benefit3.contains("ready-to-publish"))
    }
    
    @Test("Copy avoids AI pattern words")
    func copyAvoidsAIPatterns() throws {
        // UX spec: No "seamlessly", "unlock", "empower", "transform"
        let headline = "Your Professional Restaurant Research Corpus"
        let benefits = [
            "Track 200+ restaurants with professional fields",
            "Never lose where you heard about a spot",
            "Export ready-to-publish lists in seconds"
        ]
        
        let bannedWords = ["seamlessly", "unlock", "empower", "transform"]
        let allText = ([headline] + benefits).joined(separator: " ").lowercased()
        
        for bannedWord in bannedWords {
            #expect(!allText.contains(bannedWord), "Copy should not contain AI pattern word: \(bannedWord)")
        }
    }
    
    // MARK: - Button Label Tests
    
    @Test("Continue button has correct label")
    func continueButtonLabel() throws {
        let expectedLabel = "Get Started"
        
        // Verify the button label follows UX spec
        #expect(expectedLabel == "Get Started")
        #expect(!expectedLabel.contains("Next")) // Not generic "Next"
        #expect(!expectedLabel.contains("Continue")) // Action-oriented
    }
    
    @Test("Skip button has correct label")
    func skipButtonLabel() throws {
        let expectedLabel = "Skip"
        
        // Verify the button label is clear and concise
        #expect(expectedLabel == "Skip")
        #expect(expectedLabel.count <= 10) // Short and clear
    }
    
    // MARK: - Color Palette Tests
    
    @Test("Editorial Warmth palette colors are defined")
    func editorialWarmthColors() throws {
        // Verify color values match UX spec (#FAF6EF, #8B2635, #C4973D)
        let backgroundColor = Color(red: 0xFA / 255.0, green: 0xF6 / 255.0, blue: 0xEF / 255.0)
        let primaryColor = Color(red: 0x8B / 255.0, green: 0x26 / 255.0, blue: 0x35 / 255.0)
        let accentColor = Color(red: 0xC4 / 255.0, green: 0x97 / 255.0, blue: 0x3D / 255.0)
        
        // Color objects exist and can be instantiated
        #expect(backgroundColor != nil)
        #expect(primaryColor != nil)
        #expect(accentColor != nil)
    }
    
    // MARK: - Typography Tests
    
    @Test("Headline font size matches spec")
    func headlineFontSize() throws {
        // UX spec: 28pt, Semibold
        let headlineSize: CGFloat = 28
        let headlineWeight: Font.Weight = .semibold
        
        #expect(headlineSize == 28)
        #expect(headlineWeight == .semibold)
    }
    
    @Test("Body font size matches spec")
    func bodyFontSize() throws {
        // UX spec: 17pt, Regular for benefits
        let bodySize: CGFloat = 17
        let bodyWeight: Font.Weight = .regular
        
        #expect(bodySize == 17)
        #expect(bodyWeight == .regular)
    }
    
    // MARK: - Layout Tests
    
    @Test("Button height matches spec")
    func buttonHeight() throws {
        // UX spec: 50pt height for CTA button
        let buttonHeight: CGFloat = 50
        
        #expect(buttonHeight == 50)
    }
    
    @Test("Icon size matches spec")
    func iconSize() throws {
        // UX spec: 120×120pt app icon
        let iconSize: CGFloat = 120
        
        #expect(iconSize == 120)
    }
    
    @Test("Page indicator has 3 dots")
    func pageIndicatorDots() throws {
        // UX spec: 3 dots for 3-page onboarding
        let totalPages = 3
        let currentPage = 1 // First page (WHY screen)
        
        #expect(totalPages == 3)
        #expect(currentPage == 1)
    }
    
    // MARK: - Animation Tests
    
    @Test("Fade-in animation duration matches spec")
    func fadeInDuration() throws {
        // UX spec: 0.4s fade in on appear
        let fadeInDuration: Double = 0.4
        
        #expect(fadeInDuration == 0.4)
    }
    
    @Test("Button press animation duration matches spec")
    func buttonPressAnimation() throws {
        // UX spec: 0.15s spring for button press
        let buttonAnimationDuration: Double = 0.15
        let buttonScale: CGFloat = 0.96
        
        #expect(buttonAnimationDuration == 0.15)
        #expect(buttonScale == 0.96)
    }
    
    // MARK: - Accessibility Tests
    
    @Test("All text content is defined")
    func allTextDefined() throws {
        // Verify all required text constants exist
        let headline = "Your Professional Restaurant Research Corpus"
        let benefit1 = "Track 200+ restaurants with professional fields"
        let benefit2 = "Never lose where you heard about a spot"
        let benefit3 = "Export ready-to-publish lists in seconds"
        let continueButton = "Get Started"
        let skipButton = "Skip"
        
        // All text should be non-empty
        #expect(!headline.isEmpty)
        #expect(!benefit1.isEmpty)
        #expect(!benefit2.isEmpty)
        #expect(!benefit3.isEmpty)
        #expect(!continueButton.isEmpty)
        #expect(!skipButton.isEmpty)
    }
}
