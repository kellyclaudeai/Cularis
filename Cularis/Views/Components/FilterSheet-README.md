# FilterSheet Component

**Story:** 3.4 - Filter Sheet UI & Coverage Status Filter  
**Platform:** iOS  
**Dependencies:** Story 3.3 (FilterState, FilterButton)

## Overview

FilterSheet is a SwiftUI sheet presentation that provides filter options for the restaurant list. Story 3.4 implements the first filter: Coverage Status, with multi-select capability.

## Implementation

### File Structure

```
Cularis/
├── Views/Components/
│   ├── FilterSheet.swift        # Main filter sheet UI
│   └── FilterButton.swift       # Filter button with badge (Story 3.3)
├── Models/
│   ├── FilterState.swift        # Filter state model (Story 3.3)
│   └── Restaurant.swift         # CoverageStatus enum
└── Views/Restaurant/
    └── HomeListView.swift       # Integration point

CularisTests/
└── FilterSheetTests.swift       # Unit tests
```

### Features Implemented

✅ **Sheet Presentation**
- Medium detent (half-screen) with drag indicator
- NavigationStack with "Filters" title
- Close button (X icon) in navigation bar

✅ **Coverage Status Filter Section**
- 4 checkboxes: Want to Visit, Visited, Reviewed, Published
- Multi-select: can select 0-4 statuses simultaneously
- Visual feedback: `checkmark.circle.fill` (wine red) when selected, `circle` (muted) when unselected
- Haptic feedback on toggle

✅ **Clear All Button**
- Top-right navigation bar placement
- Clears all filters across all categories
- Disabled when no filters active (visual: muted text)
- Haptic feedback (success notification)

✅ **Apply Button**
- Bottom safe area inset (full-width, 50pt height)
- Primary wine red background (#8B2635)
- Dismisses sheet via `@Environment(\.dismiss)`
- Haptic feedback (medium impact)

✅ **FilterState Integration**
- Two-way binding: `@Binding var filterState: FilterState`
- Updates FilterState.coverageStatuses Set in real-time
- Integrates with existing FilterState.clearAll() and activeFilterCount

✅ **Accessibility**
- Dynamic labels: "Want to Visit, selected" / "not selected"
- Hints: "Double tap to toggle selection"
- `.isSelected` trait for selected items
- Clear All button has appropriate disabled hint

## Usage

### Basic Integration

```swift
import SwiftUI

struct MyView: View {
    @State private var filterState = FilterState()
    @State private var showFilterSheet = false
    
    var body: some View {
        Button("Open Filters") {
            showFilterSheet = true
        }
        .sheet(isPresented: $showFilterSheet) {
            FilterSheet(filterState: $filterState)
        }
    }
}
```

### With FilterButton (Story 3.3)

```swift
// In HomeListView.swift
@State private var filterState = FilterState()
@State private var showingFilterSheet = false

// Toolbar button
FilterButton(activeCount: filterState.activeFilterCount) {
    showingFilterSheet = true
}

// Sheet presentation
.sheet(isPresented: $showingFilterSheet) {
    FilterSheet(filterState: $filterState)
}
```

### Filtering Restaurants

```swift
let filteredRestaurants = restaurants.filter { restaurant in
    filterState.matches(restaurant)
}
```

## Design Specs

### Colors (Candlelight & Wine palette)

```swift
Wine Red (Primary):   #8B2635 (rgb: 139, 38, 53)
Muted Text:           #8B7B6A (rgb: 139, 123, 106)
```

### Typography

- Title: 17pt, Semibold, inline navigation bar
- Section Label: 15pt, Semibold
- Checkbox Text: 17pt, Regular
- Button Text: 15pt (Clear All), 17pt Semibold (Apply)

### Spacing

- Section padding: 20pt
- Checkbox spacing: 12pt between items
- Bottom safe area inset for Apply button

### Icons

- Checkmark selected: `checkmark.circle.fill` (22pt, wine red)
- Checkmark unselected: `circle` (22pt, muted)
- Close button: `xmark` (16pt, semibold, secondary)

## Testing

### Unit Tests

**File:** `CularisTests/FilterSheetTests.swift`

**Coverage:**
- Initial state rendering
- Coverage status selection/deselection
- Multi-select behavior
- Clear All functionality
- Apply button (state preservation)
- FilterState binding (two-way sync)
- Edge cases (empty, single, duplicate inserts)
- Accessibility labels

### Running Tests

```bash
# Run all FilterSheet tests
xcodebuild test -scheme Cularis \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:CularisTests/FilterSheetTests

# Run specific test
xcodebuild test -scheme Cularis \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:CularisTests/FilterSheetTests/testFilterSheet_multiSelect_allowsMultipleCoverageStatuses
```

### Manual Testing

**Previews:**
1. **No Filters Active** - Empty state with Clear All disabled
2. **Some Filters Active** - 2 statuses selected (visited, reviewed)
3. **All Coverage Statuses Selected** - All 4 checkmarks
4. **Interactive Demo** - Full integration with state display

Run previews in Xcode:
```
File > Open > FilterSheet.swift
Canvas > Show Preview (⌥⌘↵)
```

## Architecture

### State Management

```
HomeListView
    ├── @State filterState: FilterState
    ├── @State showingFilterSheet: Bool
    └── .sheet(isPresented: $showingFilterSheet)
            └── FilterSheet(filterState: $filterState)
                    ├── @Binding var filterState (two-way sync)
                    └── @Environment(\.dismiss)
```

### Data Flow

1. User taps FilterButton in HomeListView toolbar
2. `showingFilterSheet` = true → sheet presents
3. User toggles coverage status checkboxes
4. FilterSheet updates `filterState.coverageStatuses` Set
5. FilterState.activeFilterCount updates automatically
6. FilterButton badge reflects new count
7. User taps "Apply" → sheet dismisses
8. HomeListView filters restaurants using `filterState.matches(restaurant)`

### Future Extensions (Story 3.5+)

The FilterSheet architecture supports additional filter sections:

```swift
// Story 3.5: Additional Filters
- Cuisine Type (multi-select)
- City (multi-select, dynamic list)
- Source Type (multi-select)
- Tags (multi-select, dynamic list)
```

All sections will follow the same pattern:
1. Section with label (15pt, Semibold)
2. VStack of checkboxes (12pt spacing)
3. FilterState Set<T> property binding
4. Same visual style and haptics

## UX Design Reference

**Source:** `_bmad-output/planning-artifacts/ux-design.md § 7. Filter Sheet`

**Key Design Decisions:**
- Medium detent (not full-screen) for quick filtering
- Drag indicator visible (standard iOS dismissal)
- Apply button in bottom safe area (not toolbar) for thumb-reachable "done" action
- Multi-select within categories (OR logic)
- AND logic between filter categories (coverage + cuisine + city...)
- Clear All resets everything, not per-section (simpler mental model)

## Acceptance Criteria

✅ Filter sheet view (SwiftUI sheet presentation)  
✅ "Filters" title with close button  
✅ Coverage status filter section (4 checkboxes)  
✅ Multi-select: can select multiple coverage statuses  
✅ "Clear All" button (clears all filters)  
✅ "Apply" button (dismisses sheet, applies filters)  
✅ Integration with FilterState model (from Story 3.3)  
✅ Unit tests for filter sheet  

## Story Complete

**Estimated Effort:** 2 hours  
**Actual Effort:** ~1.5 hours (including tests and documentation)

**Blocks:** Story 3.5 (Additional Filters) - UNBLOCKED ✅

**Next Steps:**
1. Story 3.5: Add Cuisine, City, Source, Tags filter sections
2. Verify filtering works end-to-end with real restaurant data
3. Test on physical device for haptic feedback quality
