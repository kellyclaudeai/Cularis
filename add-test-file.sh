#!/bin/bash

# Script to add HomeListViewFilterTests.swift to Xcode project
# Story 3.6: Apply Filters to Home List

echo "Adding HomeListViewFilterTests.swift to Xcode project..."

cd "$(dirname "$0")"

# Method 1: Try using xed (Xcode editor command)
if command -v xed &> /dev/null; then
    echo "Opening file in Xcode..."
    xed -a "CularisTests/HomeListViewFilterTests.swift"
    echo ""
    echo "✅ File opened in Xcode"
    echo "   Please add it to the CularisTests target if not already added"
    echo "   (It should appear in the Project Navigator)"
else
    echo "⚠️  xed command not found"
fi

# Method 2: Manual instructions
echo ""
echo "Manual steps to add the file:"
echo "1. Open Xcode project: Cularis.xcodeproj"
echo "2. In Project Navigator, right-click on 'CularisTests' folder"
echo "3. Select 'Add Files to \"Cularis\"...'"
echo "4. Navigate to and select: CularisTests/HomeListViewFilterTests.swift"
echo "5. Ensure 'CularisTests' target is checked"
echo "6. Click 'Add'"
echo ""
echo "File location: $(pwd)/CularisTests/HomeListViewFilterTests.swift"
echo ""
echo "Once added, run tests with:"
echo "xcodebuild test -scheme Cularis -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:CularisTests/HomeListViewFilterTests"
