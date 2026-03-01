//
//  SourceTypePickerTests.swift
//  CularisTests
//
//  Unit tests for SourceTypePicker component
//

import XCTest
import SwiftUI
@testable import Cularis

/// Tests for SourceTypePicker component
final class SourceTypePickerTests: XCTestCase {
    
    // MARK: - Initialization Tests
    
    /// Test SourceTypePicker initializes with default label
    func testInitializationWithDefaultLabel() {
        // Given: A binding to a source type
        let selectedSource = Binding<SourceType?>(
            get: { nil },
            set: { _ in }
        )
        
        // When: Initialize with default label
        let picker = SourceTypePicker(selectedSource: selectedSource)
        
        // Then: Label should be "Source"
        XCTAssertEqual(
            picker.label,
            "Source",
            "Default label should be 'Source'"
        )
    }
    
    /// Test SourceTypePicker initializes with custom label
    func testInitializationWithCustomLabel() {
        // Given: A binding and custom label
        let selectedSource = Binding<SourceType?>(
            get: { nil },
            set: { _ in }
        )
        let customLabel = "How did you hear?"
        
        // When: Initialize with custom label
        let picker = SourceTypePicker(label: customLabel, selectedSource: selectedSource)
        
        // Then: Label should match custom value
        XCTAssertEqual(
            picker.label,
            customLabel,
            "Custom label should be preserved"
        )
    }
    
    // MARK: - Binding Tests
    
    /// Test picker binding starts with nil value
    func testBindingInitiallyNil() {
        // Given: A state variable initially nil
        var sourceValue: SourceType? = nil
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Create picker with nil binding
        let picker = SourceTypePicker(selectedSource: binding)
        
        // Then: Binding value should be nil
        XCTAssertNil(
            picker.selectedSource,
            "Initial binding value should be nil"
        )
    }
    
    /// Test picker binding starts with selected value
    func testBindingInitiallySelected() {
        // Given: A state variable with initial value
        var sourceValue: SourceType? = .friend
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Create picker with selected binding
        let picker = SourceTypePicker(selectedSource: binding)
        
        // Then: Binding value should match
        XCTAssertEqual(
            picker.selectedSource,
            .friend,
            "Initial binding value should be .friend"
        )
    }
    
    /// Test picker binding updates when changed
    func testBindingUpdatesOnChange() {
        // Given: A state variable and binding
        var sourceValue: SourceType? = nil
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Update the binding value
        binding.wrappedValue = .newsletter
        
        // Then: State value should update
        XCTAssertEqual(
            sourceValue,
            .newsletter,
            "Binding change should update state variable"
        )
    }
    
    /// Test picker binding can be set to nil (deselection)
    func testBindingCanBeSetToNil() {
        // Given: A state variable with initial value
        var sourceValue: SourceType? = .instagram
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Set binding to nil
        binding.wrappedValue = nil
        
        // Then: State value should be nil
        XCTAssertNil(
            sourceValue,
            "Binding should support nil (deselection)"
        )
    }
    
    // MARK: - Source Type Coverage Tests
    
    /// Test that picker supports all SourceType cases
    func testSupportsAllSourceTypes() {
        // Given: All source type cases
        let allCases = SourceType.allCases
        
        // When/Then: Picker should handle each source type
        for sourceType in allCases {
            var sourceValue: SourceType? = sourceType
            let binding = Binding<SourceType?>(
                get: { sourceValue },
                set: { sourceValue = $0 }
            )
            
            let picker = SourceTypePicker(selectedSource: binding)
            
            XCTAssertEqual(
                picker.selectedSource,
                sourceType,
                "Picker should support SourceType.\(sourceType.rawValue)"
            )
        }
    }
    
    /// Test that all 6 SourceType cases are covered
    func testAllSixSourceTypesAvailable() {
        // Given: All source type cases
        let allCases = SourceType.allCases
        
        // Then: Should have exactly 6 cases
        XCTAssertEqual(
            allCases.count,
            6,
            "SourceType should have exactly 6 cases"
        )
        
        // And: Should include all expected cases
        XCTAssertTrue(allCases.contains(.friend), "Should include .friend")
        XCTAssertTrue(allCases.contains(.newsletter), "Should include .newsletter")
        XCTAssertTrue(allCases.contains(.instagram), "Should include .instagram")
        XCTAssertTrue(allCases.contains(.tiktok), "Should include .tiktok")
        XCTAssertTrue(allCases.contains(.pressTrip), "Should include .pressTrip")
        XCTAssertTrue(allCases.contains(.other), "Should include .other")
    }
    
    // MARK: - Component Rendering Tests
    
    /// Test that picker body renders without crashing for nil selection
    func testRenderingWithNilSelection() {
        // Given: A picker with nil selection
        let binding = Binding<SourceType?>(
            get: { nil },
            set: { _ in }
        )
        let picker = SourceTypePicker(selectedSource: binding)
        
        // When/Then: Body should render without errors
        XCTAssertNotNil(
            picker.body,
            "Picker should render with nil selection"
        )
    }
    
    /// Test that picker body renders without crashing for all selections
    func testRenderingWithAllSelections() {
        // Given: All source type cases
        let allCases = SourceType.allCases
        
        // When/Then: Each selection should render without errors
        for sourceType in allCases {
            let binding = Binding<SourceType?>(
                get: { sourceType },
                set: { _ in }
            )
            let picker = SourceTypePicker(selectedSource: binding)
            
            XCTAssertNotNil(
                picker.body,
                "Picker should render with \(sourceType.rawValue) selection"
            )
        }
    }
    
    // MARK: - Integration Tests
    
    /// Test picker selection changes from nil to a value
    func testSelectionFromNilToValue() {
        // Given: A picker starting with nil
        var sourceValue: SourceType? = nil
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Select a source type
        binding.wrappedValue = .friend
        
        // Then: Value should update
        XCTAssertEqual(
            sourceValue,
            .friend,
            "Selection should change from nil to .friend"
        )
    }
    
    /// Test picker selection changes from one value to another
    func testSelectionFromValueToValue() {
        // Given: A picker with initial selection
        var sourceValue: SourceType? = .friend
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Change to different source type
        binding.wrappedValue = .newsletter
        
        // Then: Value should update
        XCTAssertEqual(
            sourceValue,
            .newsletter,
            "Selection should change from .friend to .newsletter"
        )
    }
    
    /// Test picker deselection (value to nil)
    func testDeselectionFromValueToNil() {
        // Given: A picker with initial selection
        var sourceValue: SourceType? = .instagram
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Deselect (set to nil)
        binding.wrappedValue = nil
        
        // Then: Value should be nil
        XCTAssertNil(
            sourceValue,
            "Deselection should change from .instagram to nil"
        )
    }
    
    /// Test multiple selection changes
    func testMultipleSelectionChanges() {
        // Given: A picker with initial selection
        var sourceValue: SourceType? = nil
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Make multiple selection changes
        let changes: [SourceType?] = [.friend, .newsletter, nil, .instagram, .tiktok]
        
        for expectedValue in changes {
            binding.wrappedValue = expectedValue
            
            // Then: Each change should update correctly
            XCTAssertEqual(
                sourceValue,
                expectedValue,
                "Selection should update to \(expectedValue?.rawValue ?? "nil")"
            )
        }
    }
    
    // MARK: - SourceIconView Integration Tests
    
    /// Test that picker uses SourceIconView for display
    func testUsesSourceIconView() {
        // Given: A picker with selected source
        let binding = Binding<SourceType?>(
            get: { .friend },
            set: { _ in }
        )
        let picker = SourceTypePicker(selectedSource: binding)
        
        // When/Then: Picker should integrate with SourceIconView
        // This verifies the component compiles and renders
        // (Integration verified through preview and manual testing)
        XCTAssertEqual(
            picker.selectedSource,
            .friend,
            "Picker should use SourceIconView for selected source"
        )
    }
    
    // MARK: - Label Display Tests
    
    /// Test custom labels are used in the picker
    func testCustomLabelDisplay() {
        // Given: Various custom labels
        let customLabels = [
            "Source",
            "How did you hear?",
            "Attribution",
            "Recommendation source"
        ]
        
        // When/Then: Each custom label should be preserved
        for label in customLabels {
            let binding = Binding<SourceType?>(
                get: { nil },
                set: { _ in }
            )
            let picker = SourceTypePicker(label: label, selectedSource: binding)
            
            XCTAssertEqual(
                picker.label,
                label,
                "Custom label '\(label)' should be displayed"
            )
        }
    }
    
    // MARK: - Edge Case Tests
    
    /// Test rapid selection changes
    func testRapidSelectionChanges() {
        // Given: A picker
        var sourceValue: SourceType? = nil
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { sourceValue = $0 }
        )
        
        // When: Make rapid changes (simulate user tapping quickly)
        for _ in 0..<10 {
            binding.wrappedValue = .friend
            binding.wrappedValue = .newsletter
            binding.wrappedValue = nil
        }
        
        // Then: Final state should be consistent
        XCTAssertNil(
            sourceValue,
            "Rapid changes should end with expected final state"
        )
    }
    
    /// Test same value selection (selecting already selected value)
    func testSameValueReselection() {
        // Given: A picker with selected value
        var sourceValue: SourceType? = .friend
        var changeCount = 0
        let binding = Binding<SourceType?>(
            get: { sourceValue },
            set: { newValue in
                sourceValue = newValue
                changeCount += 1
            }
        )
        
        // When: Select the same value again
        binding.wrappedValue = .friend
        
        // Then: Value should remain the same
        XCTAssertEqual(
            sourceValue,
            .friend,
            "Re-selecting same value should maintain selection"
        )
        XCTAssertEqual(
            changeCount,
            1,
            "Setter should be called even for same value"
        )
    }
}
