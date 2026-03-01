# FilterSheet Manual Testing Guide - Story 3.5

## Quick Visual Verification

Open Xcode and run the **"Interactive Demo"** preview from `FilterSheet.swift`:

1. Open `/Users/austenallred/clawd/bmad-factory/projects/cularis/Cularis/Views/Components/FilterSheet.swift`
2. In Xcode, find the preview section at the bottom
3. Run the **"Interactive Demo"** preview
4. Tap "Open Filter Sheet"

You should see:

### ✅ All 5 Filter Sections

**1. Coverage Status** (4 options)
- Want to Visit
- Visited
- Reviewed
- Published

**2. Cuisine** (5 unique options from sample data)
- American
- BBQ
- Fine Dining
- Italian
- Nordic

**3. City** (3 unique options)
- Austin
- Copenhagen
- Modena

**4. Source Type** (6 options with icons)
- 👤 Friend
- ✉️ Newsletter
- 📷 Instagram
- 🎵 TikTok
- ✈️ Press Trip
- ❓ Other

**5. Tags** (5 unique options)
- Casual
- Local Favorite
- Michelin
- Seasonal
- Tasting Menu

### ✅ Interaction Tests

1. **Select multiple items across sections**
   - Tap several cuisines
   - Tap several cities
   - Tap several source types
   - Tap several tags
   - Watch the "Active Filters" count increment

2. **Verify Clear All**
   - Tap "Clear All" button (top right)
   - All selections should clear
   - Active count should return to 0

3. **Verify Apply**
   - Select some filters
   - Tap "Apply Filters" button (bottom)
   - Sheet should dismiss
   - Selections should persist in the demo view

4. **Verify Empty States**
   - Run the **"Empty Restaurants"** scenario (modify preview)
   - Cuisine, City, and Tags sections should show "No [type] available"
   - Source Type section should still show all 6 options (not data-dependent)

### ✅ Visual Consistency

All sections should have:
- Consistent spacing (12px between items)
- Same checkbox style (circle → checkmark.circle.fill)
- Same color scheme (wine red for selected, muted text for unselected)
- Haptic feedback on toggle
- Accessibility labels

### ✅ Dynamic Population

The **"All Filters Populated"** preview demonstrates:
- 5 restaurants with diverse data
- Cuisines: American, BBQ, Fine Dining, French, Italian, Japanese, Nordic, Seafood, Sushi
- Cities: Austin, Copenhagen, Modena, New York
- Tags: Casual, Contemporary, Local Favorite, Michelin, Seafood, Seasonal, Sushi, Tasting Menu

All options should be alphabetically sorted.

---

## Integration Test (HomeListView)

1. Build and run the app in the simulator
2. Navigate to the home screen (restaurant list)
3. Tap the Filter button (top right)
4. Verify all 5 sections appear
5. Select filters and tap Apply
6. Verify the filter button badge shows the active count

---

## Test Data Scenarios

### Scenario 1: Empty Database
- No cuisines listed
- No cities listed
- No tags listed
- Source types still show (enum-based)

### Scenario 2: Single Restaurant
- Shows only that restaurant's cuisines
- Shows only that restaurant's city
- Shows only that restaurant's tags

### Scenario 3: Diverse Data
- Unique cuisines extracted and sorted
- Unique cities extracted and sorted
- Unique tags extracted and sorted
- Duplicates automatically removed by Set

---

## Expected Behavior

✅ **Multi-select:** Can select multiple items in each section  
✅ **Persistence:** Selections persist when sheet reopens  
✅ **Clear All:** Clears all sections simultaneously  
✅ **Apply:** Dismisses sheet, preserves selections  
✅ **Dynamic:** Options update based on restaurant data  
✅ **Sorted:** All dynamic options alphabetically sorted  
✅ **Icons:** Source types display appropriate SF Symbols  

---

## Known Limitations

- **No search:** Large option lists (e.g., 50+ cuisines) may require scrolling
- **No "Select All":** Future enhancement for convenience
- **No section headers collapse:** All sections always visible

---

## Next Integration Point

When Story 3.6 is implemented, the filtered restaurant list should update in real-time based on these filter selections using `FilterState.matches()`.
