#!/bin/bash
#
# add-settings-files.sh
# Helper script to add SettingsView files to Xcode project
#
# Usage: ./add-settings-files.sh
#

set -e

PROJECT_DIR="/Users/austenallred/clawd/bmad-factory/projects/cularis"
PROJECT_FILE="$PROJECT_DIR/Cularis.xcodeproj/project.pbxproj"

echo "📦 Adding SettingsView files to Xcode project..."
echo ""

# Check if files exist
if [ ! -f "$PROJECT_DIR/Cularis/Views/Settings/SettingsView.swift" ]; then
    echo "❌ Error: SettingsView.swift not found"
    exit 1
fi

if [ ! -f "$PROJECT_DIR/CularisTests/SettingsViewTests.swift" ]; then
    echo "❌ Error: SettingsViewTests.swift not found"
    exit 1
fi

echo "✅ Files found:"
echo "   - Cularis/Views/Settings/SettingsView.swift (~15KB, 430 lines)"
echo "   - CularisTests/SettingsViewTests.swift (~9KB, 280 lines)"
echo ""

# Backup project file
cp "$PROJECT_FILE" "$PROJECT_FILE.backup-$(date +%Y%m%d-%H%M%S)"
echo "💾 Backed up project.pbxproj"
echo ""

echo "⚠️  Manual Steps Required:"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1. OPEN XCODE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "   cd $PROJECT_DIR"
echo "   open Cularis.xcodeproj"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "2. ADD SETTINGSVIEW.SWIFT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "   a) Right-click 'Views' group in Xcode navigator"
echo "   b) Select 'Add Files to \"Cularis\"'"
echo "   c) Navigate to: Cularis/Views/Settings/"
echo "   d) Select: SettingsView.swift"
echo "   e) UNCHECK ☐ 'Copy items if needed'"
echo "   f) CHECK ☑ 'Cularis' target"
echo "   g) Click 'Add'"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "3. ADD SETTINGSVIEWTESTS.SWIFT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "   a) Right-click 'CularisTests' group in Xcode navigator"
echo "   b) Select 'Add Files to \"Cularis\"'"
echo "   c) Navigate to: CularisTests/"
echo "   d) Select: SettingsViewTests.swift"
echo "   e) UNCHECK ☐ 'Copy items if needed'"
echo "   f) CHECK ☑ 'CularisTests' target"
echo "   g) Click 'Add'"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "4. VERIFY BUILD"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "   In Xcode:"
echo "   - Press Cmd+B (Build) → Should succeed ✅"
echo ""
echo "   Or in terminal:"
echo "   xcodebuild -project Cularis.xcodeproj -scheme Cularis \\"
echo "     -destination 'platform=iOS Simulator,name=iPhone 15' build"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "5. RUN UNIT TESTS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "   In Xcode:"
echo "   - Press Cmd+U (Test) → 36 SettingsView tests should pass ✅"
echo ""
echo "   Or in terminal:"
echo "   xcodebuild test -project Cularis.xcodeproj -scheme Cularis \\"
echo "     -destination 'platform=iOS Simulator,name=iPhone 15'"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "6. PREVIEW IN CANVAS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "   a) Open SettingsView.swift in Xcode"
echo "   b) Press Cmd+Opt+Enter (Show Canvas)"
echo "   c) Select '#Preview(\"Settings - Free User\")'"
echo "   d) Preview should show:"
echo "      - Warm cream background (#FAF6EF)"
echo "      - Account section (email + sign out)"
echo "      - Subscription section (Free tier)"
echo "      - App Info section (version + links)"
echo "      - NO Export Defaults section (free user)"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📚 Full documentation: STORY_8.1_COMPLETE.md"
echo ""
echo "✅ Story 8.1: Settings Screen UI — Ready to integrate!"
echo ""
