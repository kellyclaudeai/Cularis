#!/bin/bash
#
# add-onboarding-files.sh
# Helper script to add OnboardingWhyView files to Xcode project
#
# Usage: ./add-onboarding-files.sh
#

set -e

PROJECT_DIR="/Users/austenallred/clawd/bmad-factory/projects/cularis"
PROJECT_FILE="$PROJECT_DIR/Cularis.xcodeproj/project.pbxproj"

echo "📦 Adding OnboardingWhyView files to Xcode project..."
echo ""

# Check if files exist
if [ ! -f "$PROJECT_DIR/Cularis/Views/Onboarding/OnboardingWhyView.swift" ]; then
    echo "❌ Error: OnboardingWhyView.swift not found"
    exit 1
fi

if [ ! -f "$PROJECT_DIR/CularisTests/OnboardingWhyViewTests.swift" ]; then
    echo "❌ Error: OnboardingWhyViewTests.swift not found"
    exit 1
fi

echo "✅ Files found:"
echo "   - Cularis/Views/Onboarding/OnboardingWhyView.swift"
echo "   - CularisTests/OnboardingWhyViewTests.swift"
echo ""

# Generate UUIDs for file references
VIEW_FILE_UUID=$(uuidgen | tr '[:lower:]' '[:upper:]' | tr -d '-' | cut -c 1-24)
VIEW_BUILD_UUID=$(uuidgen | tr '[:lower:]' '[:upper:]' | tr -d '-' | cut -c 1-24)
TEST_FILE_UUID=$(uuidgen | tr '[:lower:]' '[:upper:]' | tr -d '-' | cut -c 1-24)
TEST_BUILD_UUID=$(uuidgen | tr '[:lower:]' '[:upper:]' | tr -d '-' | cut -c 1-24)

echo "🔑 Generated UUIDs:"
echo "   View File Ref: $VIEW_FILE_UUID"
echo "   View Build File: $VIEW_BUILD_UUID"
echo "   Test File Ref: $TEST_FILE_UUID"
echo "   Test Build File: $TEST_BUILD_UUID"
echo ""

# Backup project file
cp "$PROJECT_FILE" "$PROJECT_FILE.backup"
echo "💾 Backed up project.pbxproj to project.pbxproj.backup"
echo ""

echo "⚠️  Manual Steps Required:"
echo ""
echo "1. Open Xcode:"
echo "   cd $PROJECT_DIR"
echo "   open Cularis.xcodeproj"
echo ""
echo "2. Add OnboardingWhyView.swift:"
echo "   - Right-click 'Views' group in Xcode"
echo "   - Select 'Add Files to \"Cularis\"'"
echo "   - Navigate to Cularis/Views/Onboarding/"
echo "   - Select OnboardingWhyView.swift"
echo "   - UNCHECK 'Copy items if needed'"
echo "   - CHECK 'Cularis' target"
echo "   - Click 'Add'"
echo ""
echo "3. Add OnboardingWhyViewTests.swift:"
echo "   - Right-click 'CularisTests' group in Xcode"
echo "   - Select 'Add Files to \"Cularis\"'"
echo "   - Navigate to CularisTests/"
echo "   - Select OnboardingWhyViewTests.swift"
echo "   - UNCHECK 'Copy items if needed'"
echo "   - CHECK 'CularisTests' target"
echo "   - Click 'Add'"
echo ""
echo "4. Verify in Xcode:"
echo "   - Cmd+B to build (should succeed)"
echo "   - Cmd+U to run tests (15 tests should pass)"
echo ""
echo "📚 See STORY_7.1_COMPLETE.md for full instructions"
echo ""

# Note: Programmatic modification of .pbxproj is complex and error-prone
# The Xcode file format is not designed for manual editing
# Using Xcode GUI is the safest approach

echo "✨ Files are ready to be added to Xcode!"
