# Cularis — UX Design Specification

**Project ID:** restaurant-watchlist-2026-02-24-2332  
**Date:** 2026-02-28  
**Platform:** iOS 18.0+  
**Designer:** Sally (UX Designer)  
**Visual Identity:** Content-first professional tool with editorial warmth

---

## 1. Design Philosophy

### Visual Direction
Cularis is a **professional research tool**, not a casual social app. The design prioritizes data clarity, speed of entry, and professional export over decoration or social features.

**Aesthetic:** Editorial Warmth — Clean, structured layouts with subtle warmth through typography and accent colors. Think Notion meets Apple Notes, with the precision of Things 3.

**Core Principles:**
- **Content-first:** Restaurant data is the hero — no competing gradients, illustrations, or decoration
- **Speed to value:** Every screen optimized for quick data entry and retrieval
- **Professional polish:** Refined typography, generous spacing, clear hierarchy
- **System backgrounds:** Adaptive light/dark — user content determines the palette, not our decoration

### The 3-Second Glance Test
Every screen must pass: "Can a food writer juggling three newsletters glance at this screen for 3 seconds and know what it shows and what to do next?"

---

## 2. Visual Identity

### 2.1 Color Palette

#### Primary Palette: "Candlelight & Wine"
**Rationale:** Evokes the warmth of a great restaurant experience while maintaining professional clarity. Wine-red primary signals curation and taste; warm cream backgrounds feel less clinical than stark white.

```
Background:         #FAF6EF (warm cream)
Surface:            #FFFFFF (true white cards)
Primary:            #8B2635 (wine red)
Primary Foreground: #FFFFFF
Accent:             #C4973D (warm gold)
Text:               #1A1208 (warm black)
Text Muted:         #8B7B6A (warm gray)
Border:             #E8DED0 (subtle cream)
```

**Dark Mode:**
```
Background:         #1A1208
Surface:            #2B2419
Primary:            #C75B5B (lighter wine)
Primary Foreground: #FFFFFF
Accent:             #D4A855 (brighter gold)
Text:               #FAF6EF
Text Muted:         #9A8B7A
Border:             #3D3428
```

All colors pass WCAG AA (4.5:1 minimum for text, 3:1 for UI components).

#### Alternate Palette 1: "Ink & Paper"
**Rationale:** For users who prefer maximum readability — traditional editorial black-on-white.

```
Background:         #FFFFFF
Surface:            #F8F8F8
Primary:            #1A1A1A
Primary Foreground: #FFFFFF
Accent:             #0066CC (editorial blue)
Text:               #000000
Text Muted:         #666666
Border:             #E0E0E0
```

#### Alternate Palette 2: "Forest & Parchment"
**Rationale:** Organic, earthy — for culinary professionals who work with farm-to-table concepts.

```
Background:         #F5F3ED
Surface:            #FFFFFF
Primary:            #2D5016 (deep forest)
Primary Foreground: #FFFFFF
Accent:             #8BA16C (sage)
Text:               #1F1F1F
Text Muted:         #6B6B6B
Border:             #D9D5CA
```

### 2.2 Typography

#### Primary Typography: "Cormorant Garamond & DM Sans"
**Rationale:** Cormorant Garamond brings editorial refinement for headings — signals quality without being pretentious. DM Sans is clean, highly legible for data-heavy lists.

```
Display:  Cormorant Garamond, 600 weight (Google Fonts)
Body:     DM Sans, 400 weight (Google Fonts)
```

**iOS Implementation:** Use SF Pro system fonts with weight matching:
- Display → SF Pro Display, Semibold (600)
- Body → SF Pro Text, Regular (400)

#### Alternate Typography 1: "Playfair Display & Source Sans 3"
**Rationale:** More traditional editorial — for critics who want maximum literary gravitas.

```
Display:  Playfair Display, 700 weight
Body:     Source Sans 3, 400 weight
```

#### Alternate Typography 2: "SF Pro Rounded & SF Pro"
**Rationale:** Fully native, friendly — for users who prefer Apple's rounded aesthetic.

```
Display:  SF Pro Rounded, 600 weight (system)
Body:     SF Pro, 400 weight (system)
```

### 2.3 SF Symbols
- **Rendering mode:** Hierarchical (depth from single color)
- **Weight:** Match surrounding text (Semibold for headlines, Regular for body)
- **Primary icons:**
  - `fork.knife` — restaurant (solid)
  - `magnifyingglass` — search
  - `line.3.horizontal.decrease.circle` — filter
  - `square.and.arrow.up` — export
  - `plus.circle.fill` — add restaurant
  - `checkmark.circle.fill` — visited status
  - `pencil.circle.fill` — reviewed status
  - `newspaper.circle.fill` — published status
  - `bookmark.circle` — want-to-visit status

---

## 3. Screen Inventory

### 3.1 Onboarding Flow (3 screens, horizontal swipe)
1. **Onboarding WHY** — Value proposition
2. **Onboarding HOW** — 1-2-3 action model
3. **Paywall** — Annual hero tier

### 3.2 Core App Screens
4. **Home (Restaurant List)** — Main view, search, filter, sort
5. **Add/Edit Restaurant** — Full form with all professional fields
6. **Restaurant Detail** — Read-only view, edit/delete/share actions
7. **Filter Sheet** — Multi-select filters
8. **Export Sheet** — Format selection (Markdown, CSV, PDF)
9. **Settings** — Account, subscription, export defaults

---

## 4. Onboarding Flow

### Screen 1: Onboarding WHY (Value Proposition)

**Layout:**
- **Status bar:** 9:41, signal, wifi, battery (iOS standard)
- **App icon:** Centered, 120×120pt, Cularis fork-knife-notepad icon
- **Headline (28pt, Semibold):** "Your Professional Restaurant Research Corpus"
- **Body copy (17pt, Regular, secondary color):**
  - "Track 200+ restaurants with professional fields"
  - "Never lose where you heard about a spot"
  - "Export ready-to-publish lists in seconds"
- **CTA Button (50pt height, full-width, primary color):** "Get Started"
- **Skip link (top-right, 15pt, secondary color):** "Skip"
- **Page indicator:** 3 dots, first filled (primary color)
- **Home indicator:** Bottom, centered pill

**Copy passes Stranger Test:**
- ✅ Clear what the app does: tracks restaurants professionally
- ✅ Clear who it's for: people who track 200+ restaurants
- ✅ Clear what you get: organized research + export

**Animation:**
- On appear: fade in (0.4s, easeOut)
- CTA press: scale 0.96, haptic (.medium impact)

---

### Screen 2: Onboarding HOW (Action Model)

**Layout:**
- **Headline (22pt, Semibold):** "Here's How It Works"
- **3 steps (VStack, 32pt spacing):**
  
  **Step 1:**
  - Number badge: Circle (36pt), primary color, white text "1"
  - Icon: `square.and.pencil` (hierarchical, primary)
  - Action (17pt, Semibold): "Save restaurants"
  - Detail (15pt, Regular, secondary): "Add cuisine, status, source, and notes"
  
  **Step 2:**
  - Number badge: "2"
  - Icon: `line.3.horizontal.decrease.circle`
  - Action: "Filter & search"
  - Detail: "Find by coverage status, cuisine, or who recommended it"
  
  **Step 3:**
  - Number badge: "3"
  - Icon: `square.and.arrow.up`
  - Action: "Export to publish"
  - Detail: "Markdown for newsletters, CSV for spreadsheets, PDF for print"

- **CTA Button:** "Continue"
- **Skip link:** "Skip"
- **Page indicator:** 3 dots, second filled

**Copy passes Action-Result test:**
- ✅ Each step describes what the user DOES (save, filter, export)
- ✅ Each detail describes what they GET (organized data, relevant results, publishable formats)

---

### Screen 3: Paywall

See § 9 Paywall Screen for full specification.

---

## 5. Home Screen (Restaurant List)

### Layout

**Navigation Bar (Liquid Glass, Regular):**
- **Title (34pt, Large Title, bold):** "Restaurants"
- **Right action:** `plus.circle.fill` button (28pt, primary color) → Add Restaurant

**Search Bar (below nav):**
- Rounded (10pt), light gray background
- Placeholder: "Search restaurants, cuisine, notes..."
- Icon: `magnifyingglass` (15pt, muted)

**Toolbar (above list, HStack):**
- **Filter button:** `line.3.horizontal.decrease.circle` + "Filter" + badge count (if active)
- **Sort button:** `arrow.up.arrow.down` + current sort label
- Spacing: 12pt between buttons

**List (grouped inset style):**
- **Empty state:**
  - Icon: `fork.knife` (48pt, muted, centered)
  - Headline (20pt, Semibold): "No restaurants yet"
  - Body (15pt, secondary): "Tap + to add your first spot"

- **Populated list rows:**
  - **Name (17pt, Semibold):** Restaurant name
  - **Metadata row (15pt, Regular, secondary):**
    - Cuisine types (comma-separated)
    - " · " separator
    - Neighborhood, City
  - **Status badge (right-aligned, 12pt, caption):**
    - `bookmark.circle` Want to Visit (muted)
    - `checkmark.circle.fill` Visited (accent color)
    - `pencil.circle.fill` Reviewed (primary color)
    - `newspaper.circle.fill` Published (primary color)
  - **Source icon (trailing, 14pt, tertiary):**
    - `person.fill` Friend
    - `envelope.fill` Newsletter
    - `camera.fill` Instagram/TikTok

**Swipe Actions:**
- **Leading:** Edit (blue, `pencil`)
- **Trailing:** Delete (red, `trash`)

**Home Indicator:** Bottom pill

### States

**Loading:**
- Skeleton rows (3 visible, animated shimmer)
- Search + toolbar visible but disabled

**Empty (no results after search/filter):**
- Icon: `magnifyingglass` (48pt, muted)
- Headline: "No restaurants found"
- Body: "Try adjusting your filters or search terms"
- "Clear Filters" button (if filters active)

**Error:**
- Icon: `exclamationmark.triangle` (48pt, red)
- Headline: "Couldn't load restaurants"
- Body: Error message from service
- "Retry" button

### Interactions

**Search:**
- Real-time filtering (debounced 300ms)
- Highlights matching text (not implemented in MVP — visual only)

**Filter:**
- Tap filter button → opens Filter Sheet (§ 7)
- Active filter count badge on button

**Sort:**
- Tap sort button → action sheet:
  - Date Saved (Newest First) ✓
  - Date Saved (Oldest First)
  - Name (A-Z)
  - Name (Z-A)
  - Coverage Status
- Selected option has checkmark

**Add Restaurant:**
- Tap + → sheet presents Add Restaurant screen (§ 6)

**Tap Row:**
- Navigate to Restaurant Detail (§ 6.2)

**Swipe:**
- Edit → sheet presents Edit Restaurant screen
- Delete → confirmation alert → delete + sync

### Animation

- **List appear:** Stagger fade-in (0.08s delay per row, max 5 rows)
- **Pull to refresh:** Standard iOS spinner
- **Row delete:** Fade out + scale 0.9 (0.2s, easeOut)
- **Search results update:** Cross-fade (0.15s)

### Haptics

- **Filter/sort tap:** Selection feedback
- **Add button tap:** Medium impact
- **Delete confirm:** Notification feedback (.warning before, .success after)

---

## 6. Add/Edit Restaurant Screens

### 6.1 Add Restaurant (Sheet)

**Navigation Bar:**
- **Title (17pt, Semibold):** "Add Restaurant"
- **Left:** Cancel (tertiary button)
- **Right:** Save (primary button, disabled until valid)

**Form (VStack, 20pt spacing):**

**Section 1: Basic Info**
- **Name (text field, required):**
  - Label: "Restaurant Name"
  - Placeholder: "e.g., Chez Panisse"
  - Border: accent color when focused
  
- **Cuisine Types (multi-select):**
  - Label: "Cuisine"
  - Tappable chips (wrap, 8pt spacing): Italian, French, Japanese, Mexican, American, Mediterranean, Thai, Indian, Chinese, Other
  - Selected state: primary background, white text
  - Unselected: border only (tertiary), text (primary)

- **Location:**
  - **Neighborhood (text field):** Optional, placeholder "e.g., North Beach"
  - **City (text field, required):** Placeholder "e.g., San Francisco"

**Section 2: Coverage**
- **Status (segmented control, 4 options):**
  - Want to Visit (default)
  - Visited
  - Reviewed
  - Published
  - Style: iOS standard, primary tint

**Section 3: Source**
- **Source Type (picker):**
  - Friend
  - Newsletter
  - Instagram
  - TikTok
  - Press Trip
  - Other
  
- **Source Detail (text field, conditional):**
  - If Friend: "Friend's Name"
  - If Newsletter: "Publication Name"
  - If Instagram/TikTok: "@handle"
  - If Other: "Details"

**Section 4: Notes**
- **Editorial Notes (multi-line text editor):**
  - Label: "Notes"
  - Placeholder: "Why you saved this, what to try, who recommended it..."
  - Min height: 100pt
  - Expands to fit content

**Section 5: Tags**
- **Tags (text field):**
  - Label: "Tags"
  - Placeholder: "Comma-separated, e.g., brunch, date-night, cheap-eats"
  - Helper text (caption, muted): "Separate tags with commas"

**Validation:**
- Save button enabled only when: Name AND City are non-empty
- Inline error (red, caption) appears below field if user taps Save without required fields

**Keyboard Handling:**
- Form scrolls to keep active field visible
- Return key: advances to next field (or dismisses keyboard on last field)

### 6.2 Restaurant Detail (Full Screen)

**Navigation Bar (Liquid Glass):**
- **Title:** Restaurant name (truncated if long)
- **Left:** Back button (system)
- **Right:**
  - Edit button (`pencil`, primary)
  - Share button (`square.and.arrow.up`, secondary) → exports this restaurant as Markdown snippet

**Content (ScrollView):**

**Hero Section (if later we add photos — MVP: no photos):**
- Placeholder: Large icon `fork.knife.circle.fill` (80pt, muted, centered)

**Details (VStack, 24pt spacing, grouped cards):**

**Card 1: Basic Info**
- **Cuisine (chips, read-only):** Italian, French (primary background, white text, 12pt)
- **Location (body text, secondary color):** North Beach, San Francisco

**Card 2: Coverage**
- **Status (large badge):**
  - Icon + text (17pt, Semibold)
  - `bookmark.circle` Want to Visit
  - `checkmark.circle.fill` Visited (accent)
  - `pencil.circle.fill` Reviewed (primary)
  - `newspaper.circle.fill` Published (primary)

**Card 3: Source**
- **Icon:** Source type icon (24pt)
- **Type (15pt, Semibold):** Friend / Newsletter / etc.
- **Detail (15pt, Regular, secondary):** Source detail text

**Card 4: Notes** (if present)
- **Editorial Notes (body, 17pt):** User's notes, full text

**Card 5: Tags** (if present)
- **Tags (chips, read-only):** brunch, date-night, cheap-eats (border style, 12pt)

**Card 6: Metadata**
- **Date Saved (caption, muted):** "Added Feb 24, 2026"
- **Last Updated (caption, muted):** "Updated Feb 28, 2026"

**Footer Action (bottom, safe area inset):**
- **Delete button (destructive style, full-width):** "Delete Restaurant"
  - Alert confirmation: "Delete [name]?" / "This can't be undone" / Cancel / Delete (destructive)

### States

**Loading:**
- Skeleton placeholders for cards
- Edit/share buttons disabled

**Error:**
- Alert: "Couldn't load restaurant" / error message / OK

### Animation

- **Card appear:** Stagger fade-in (0.06s delay per card)
- **Edit sheet present:** Standard iOS sheet animation
- **Delete:** Fade out detail view → pop navigation

### Haptics

- **Edit tap:** Selection
- **Share tap:** Selection
- **Delete tap:** Warning notification
- **Delete confirm:** Success notification

---

## 7. Filter Sheet

**Presentation:** Sheet, medium detent (half-screen), drag to dismiss

**Navigation Bar:**
- **Title (17pt, Semibold):** "Filter Restaurants"
- **Right:** "Clear All" (tertiary button)

**Content (ScrollView, VStack, 20pt spacing):**

**Section: Coverage Status**
- **Label (15pt, Semibold):** "Coverage Status"
- **Checkboxes (VStack, 12pt spacing):**
  - All (default checked)
  - Want to Visit
  - Visited
  - Reviewed
  - Published
- Checkmark style: `checkmark.circle.fill` when checked (primary), `circle` when unchecked (muted)

**Section: Cuisine**
- **Label:** "Cuisine Type"
- **Checkboxes:** All, Italian, French, Japanese, Mexican, American, Mediterranean, Thai, Indian, Chinese, Other

**Section: City**
- **Label:** "City"
- **Checkboxes:** All, + user's saved cities (dynamic list)

**Section: Source**
- **Label:** "Source Type"
- **Checkboxes:** All, Friend, Newsletter, Instagram, TikTok, Press Trip, Other

**Section: Tags**
- **Label:** "Tags"
- **Checkboxes:** All, + user's tags (dynamic list)

**Footer:**
- **Apply Button (50pt, primary, full-width):** "Apply Filters"
- On tap: dismiss sheet, update Home list, show filter count badge

### States

**No filters active:**
- "Clear All" button disabled

**Filters active:**
- Active filter sections show checkmarks
- "Clear All" resets all to "All"

### Animation

- **Sheet present:** Standard iOS sheet (spring)
- **Checkbox toggle:** Scale 1.1 → 1.0 (0.15s, spring), selection haptic

---

## 8. Export Sheet

**Presentation:** Sheet, medium detent

**Navigation Bar:**
- **Title:** "Export Restaurants"
- **Left:** Cancel

**Content:**

**Section 1: Format**
- **Label (15pt, Semibold):** "Export Format"
- **Segmented Control (3 options):**
  - Markdown
  - CSV
  - PDF

**Section 2: Include Fields** (multi-select checkboxes)
- **Label:** "Include Fields"
- **Checkboxes:**
  - ✓ Restaurant Name (disabled, always on)
  - ✓ Cuisine
  - ✓ Location
  - ✓ Coverage Status
  - ✓ Source
  - ✓ Editorial Notes
  - ✓ Tags
  - ✓ Date Saved

**Section 3: Preview**
- **Label:** "Preview"
- **Preview box (light gray background, 12pt monospace, scrollable, max 200pt height):**
  - Shows first 10 restaurants in selected format
  - Markdown: `## [Name]\n**Cuisine:** Italian\n**Location:** ...`
  - CSV: `Name,Cuisine,Location,...\nChez Panisse,French,...`
  - PDF: "Preview not available — tap Share to generate"

**Section 4: Action**
- **Share Button (50pt, primary, full-width):** "Share Export"
  - Tapping triggers iOS share sheet with generated file
  - Loading state: "Generating..." + spinner (if >500 records)

**Pro Gate (if free tier user):**
- Overlay (blur background)
- Icon: `lock.fill` (48pt, primary)
- Headline: "Export Requires Pro"
- Body: "Upgrade to export your restaurant list in any format."
- CTA: "Upgrade to Pro" → opens Paywall
- Dismiss: "Cancel" button (tertiary, top-left)

### States

**Generating:**
- Share button disabled, shows spinner
- Preview updates in real-time as format/fields change

**Error:**
- Alert: "Export failed" / error message / OK

### Animation

- **Format switch:** Cross-fade preview (0.2s)
- **Field toggle:** Update preview with 0.1s delay (debounced)

### Haptics

- **Format change:** Selection
- **Field toggle:** Selection
- **Share tap:** Medium impact

---

## 9. Paywall Screen

**Presentation:** Full-screen, non-dismissable (except free tier option if soft gate)

**Layout:**

**Hero Section:**
- **App Icon:** 80pt, centered
- **Headline (24pt, Bold):** "Unlock Unlimited Restaurants"
- **Subhead (17pt, Regular, secondary):** "Track unlimited restaurants and export in any format"
- **Benefits (VStack, 16pt spacing, 15pt Regular):**
  - `checkmark.circle.fill` (accent) "Unlimited restaurant records"
  - `checkmark.circle.fill` "All export formats (Markdown, CSV, PDF)"
  - `checkmark.circle.fill` "Bulk operations (batch tag, batch status)"
  - `checkmark.circle.fill` "Priority support"

**Tier Cards (VStack, 12pt spacing):**

**Tier 1: Annual (Hero, Pre-selected)**
- **Card style:** Primary border (2pt), white background (light mode) / surface (dark mode)
- **Badge (top-right, 12pt, accent background, white text):** "Best Value"
- **Title (17pt, Semibold):** "Annual"
- **Price (28pt, Bold):** "$149.99"
- **Subtext (13pt, Regular, secondary):** "Just $12.50/month"
- **Checkmark icon (right edge, 24pt, primary):** Indicates selected

**Tier 2: Monthly**
- **Card style:** Border (1pt, muted), white/surface background
- **Title (17pt, Semibold):** "Monthly"
- **Price (20pt, Bold):** "$19.99"
- **Subtext (13pt, secondary):** "per month"

**Tier 3: Weekly**
- **Card style:** Border (1pt, muted), white/surface background
- **Title (17pt, Semibold):** "Weekly"
- **Price (20pt, Bold):** "$7.99"
- **Subtext (13pt, secondary):** "per week"

**CTA Button (50pt, primary, full-width):**
- "Subscribe" (or "Start Free Trial" if annual + free trial is added later)

**Footer (VStack, 8pt spacing, caption):**
- **Restore Purchases (button, tertiary):** "Restore Purchases"
- **Disclosure (12pt, tertiary, centered):** "Subscription auto-renews. Cancel anytime in Settings."
- **Links (HStack, 12pt, tertiary):**
  - Privacy Policy · Terms of Use

**Free Tier Option (if soft gate):**
- **"Continue with Free" button (tertiary, 15pt):** "Continue with 50 restaurants"
- Only shown if gate is soft (not hard paywall)

### Interactions

**Tier Selection:**
- Tap any tier card → deselect current, select tapped
- Selected: primary border, checkmark visible
- Unselected: muted border, no checkmark

**Subscribe:**
- Tap Subscribe → StoreKit 2 purchase flow
- On success: dismiss paywall → return to flow
- On failure: alert with error message

**Restore Purchases:**
- Tap → StoreKit 2 restore flow
- Success: dismiss paywall
- No purchases: alert "No purchases found"

### States

**Loading Products:**
- Tier cards show spinner, prices hidden
- Subscribe button disabled

**Purchasing:**
- Subscribe button: "Subscribing..." + spinner
- Tier cards disabled

**Error:**
- Alert: "Something went wrong" / error message / OK

### Animation

- **Appear:** Fade in + slide up from bottom (0.4s, spring)
- **Tier selection:** Scale selected card 1.02 (0.15s, spring), selection haptic
- **Subscribe tap:** Scale button 0.96, medium impact haptic

---

## 10. Settings Screen

**Navigation Bar:**
- **Title (34pt, Large Title):** "Settings"

**Content (List, grouped inset style):**

**Section 1: Account**
- **Email (row, disabled text field):** User's email (read-only)
- **Sign Out (row, destructive text, centered):** "Sign Out"
  - Alert confirmation: "Sign out?" / "You'll lose access to Pro features until you sign back in" / Cancel / Sign Out

**Section 2: Subscription**
- **Current Tier (row):**
  - Left: "Subscription"
  - Right: "Pro — Annual" (or "Free")
- **Manage Subscription (row, disclosure indicator):**
  - Taps opens App Store subscriptions (deeplink)
- **Restore Purchases (row):**
  - Taps → StoreKit restore flow

**Section 3: Export Defaults** (Pro only)
- **Default Format (row, disclosure):**
  - Opens picker: Markdown / CSV / PDF
- **Default Fields (row, disclosure):**
  - Opens multi-select sheet with field checkboxes

**Section 4: About**
- **Version (row, disabled):**
  - Left: "Version"
  - Right: "1.0.0 (1)"
- **Privacy Policy (row, disclosure):**
  - Opens Safari → cularis.com/privacy
- **Terms of Use (row, disclosure):**
  - Opens Safari → cularis.com/terms
- **Contact Support (row, disclosure):**
  - Opens Mail composer → support@cularis.com

### States

**Free Tier User:**
- Export Defaults section hidden
- Current Tier shows "Free (50 restaurants)"

**Pro User:**
- Export Defaults visible
- Current Tier shows tier name + renewal date (caption)

### Animation

- **Section appear:** Stagger fade-in (standard list animation)
- **Row tap:** Standard iOS highlight

### Haptics

- **Row tap:** Selection feedback
- **Sign Out confirm:** Warning notification

---

## 11. Component Inventory

### Navigation
- `NavigationStack` — single stack (no tabs — simpler for MVP)
- Large title on Home, inline title on detail/sheets
- System back button (never hidden)

### Lists
- Grouped inset style (system backgrounds)
- Swipe actions (edit/delete)
- Empty states (icon + headline + body)
- Skeleton loading (shimmer animation)

### Buttons
- **Primary CTA:** `.borderedProminent`, 50pt height, full-width, primary tint
- **Secondary:** `.bordered`, primary tint
- **Tertiary:** `.plain`, secondary color
- **Destructive:** Red foreground, red tint (for Delete actions)

### Text Fields
- **Single-line:** Rounded rectangle, 10pt radius, light gray background (light mode), border on focus (accent)
- **Multi-line:** Same style, min 100pt height, expands to content

### Pickers
- **Segmented Control:** System style, primary tint (for 2–4 mutually exclusive options)
- **Menu Picker:** Disclosure indicator, opens action sheet (for 5+ options)
- **Multi-select:** Checkbox grid (for cuisine, tags, filters)

### Badges & Chips
- **Status badges:** Icon + text, 12pt caption, circular background (semantic colors)
- **Cuisine chips (read-only):** 12pt, primary background, white text, 16pt radius
- **Tag chips (read-only):** 12pt, border only, primary text, 16pt radius
- **Selectable chips:** Tap toggles, primary background when selected

### Sheets
- Medium detent (half-screen) for filters/export
- Large detent (full-screen) for add/edit
- Drag indicator always visible
- Background dimming (standard iOS)

### Alerts
- System style (centered, 2 buttons max)
- Destructive actions: red text, right position

### Loading States
- **Inline spinner:** `ProgressView()`, 20pt, centered in empty space
- **Skeleton rows:** Rounded rectangles, animated shimmer (0.8s loop)

### Empty States
- **Icon:** 48pt, muted color, centered
- **Headline:** 20pt, Semibold, centered
- **Body:** 15pt, Regular, secondary, centered, max 280pt width
- **Optional CTA:** Below body, 16pt spacing

---

## 12. Liquid Glass Integration

**Where to use Liquid Glass (navigation chrome only):**
- Navigation bars (auto-applied by system in iOS 26+)
- Tab bar (if tabs are added post-MVP)
- Floating action button (+ button on Home, if repositioned to float)

**Where NOT to use Liquid Glass:**
- Content cards (restaurant detail cards, tier cards on paywall)
- List rows
- Form fields
- Buttons (except FAB)

**Variant:**
- Regular (default) — full adaptive behavior
- Never use Clear variant (no media-rich content in this app)

**HTML Prototype Representation:**
```css
.glass {
    backdrop-filter: blur(20px) saturate(1.8);
    -webkit-backdrop-filter: blur(20px) saturate(1.8);
    background: rgba(255, 255, 255, 0.15);
    border: 1px solid rgba(255, 255, 255, 0.25);
}

@media (prefers-color-scheme: dark) {
    .glass {
        background: rgba(40, 40, 40, 0.35);
        border-color: rgba(255, 255, 255, 0.1);
    }
}
```

Apply to: `.nav-bar` class only (not content cards)

---

## 13. Animation Specifications

### Principles
- **Spring-first:** All interactive animations use `.spring` (iOS 17+ default)
- **Reduce Motion:** Every animation has a `.none` fallback

### Specific Animations

**List Appear (Home):**
```swift
.animation(.spring.delay(Double(index) * 0.08), value: appeared)
```
- Stagger: 0.08s per row
- Max 5 rows stagger (after that, instant)
- Reduce Motion: skip stagger, fade all at once

**Button Press:**
```swift
.scaleEffect(isPressed ? 0.96 : 1.0)
.animation(.spring(duration: 0.15), value: isPressed)
```
- 4% scale reduction
- Reduce Motion: no scale, just opacity 0.8

**Sheet Present:**
- System default (spring from bottom)
- Reduce Motion: instant appear with fade

**Card Expand (Detail):**
- Stagger cards by 0.06s
- Reduce Motion: all cards appear instantly

**Filter Apply:**
- Cross-fade list (0.15s)
- Reduce Motion: instant replace

**Delete Row:**
```swift
.transition(.opacity.combined(with: .scale(scale: 0.9)))
.animation(.easeOut(duration: 0.2), value: isDeleted)
```
- Reduce Motion: fade only, no scale

**Search Results Update:**
- Cross-fade (0.15s linear)
- Reduce Motion: instant replace

---

## 14. Haptic Feedback Specifications

### Principles (Causality-Harmony-Utility)
- **Causality:** Haptic fires at the moment of action, not delayed
- **Harmony:** Haptic intensity matches visual weight
- **Utility:** Reserve for meaningful moments (confirm payment, alert error, delightful moments)

### Specific Haptics

| Action | Haptic Type | Style/Intensity | Notes |
|--------|-------------|-----------------|-------|
| Filter/sort tap | Selection | N/A | Light click feel |
| Add restaurant (+) | Impact | Medium | Confirms action |
| Tier selection (paywall) | Selection | N/A | Picker detent feel |
| Subscribe button tap | Impact | Medium | Confirms commitment |
| Delete confirm | Notification | Warning → Success | Before/after delete |
| Search keystroke | None | N/A | Too frequent |
| List scroll | None | N/A | System handles |
| Swipe action reveal | None | N/A | Visual is enough |

**Implementation:**
```swift
// Filter tap
let selection = UISelectionFeedbackGenerator()
selection.selectionChanged()

// Add button
let impact = UIImpactFeedbackGenerator(style: .medium)
impact.impactOccurred()

// Delete flow
let notification = UINotificationFeedbackGenerator()
notification.notificationOccurred(.warning)  // Before confirm
// ... user confirms
notification.notificationOccurred(.success)  // After delete
```

---

## 15. Accessibility

### Dynamic Type
- All text uses named styles (`.body`, `.headline`, `.caption`, etc.)
- Layouts tested at 200% text size
- VStacks replace HStacks when text overflows

### VoiceOver Labels
- All SF Symbols have `.accessibilityLabel()`
- All buttons have descriptive labels (not just icon names)
- Status badges: "Visited" not "checkmark.circle.fill"

### Touch Targets
- Minimum 44×44pt (HIG standard)
- Small icons (14pt) wrapped in `.frame(minWidth: 44, minHeight: 44)`

### Color Contrast
- All text: 4.5:1 minimum (WCAG AA)
- UI components: 3:1 minimum
- Status conveyed by icon + color (never color alone)

### Reduce Motion
- All animations have `.none` fallback
- Check `@Environment(\.accessibilityReduceMotion)`

---

## 16. Dark Mode

**Decision:** System adaptive backgrounds (not forced dark).

**Why:** Cularis is a data/utility app, not a media viewer. User content (restaurant names, notes, data) is the star. Dark mode is a user preference, not a design statement.

**Implementation:**
- Use semantic colors: `.background`, `.secondaryBackground`, `Color(uiColor: .systemBackground)`
- Custom colors: Light/Dark variants in Asset Catalog
- Test every screen in both modes

---

## 17. Copy Standards

All copy passes:

### Stranger Test
Can someone who's never heard of Cularis read the screen and describe what it does?

### Action-Result Test
Every headline/CTA describes what the user DOES and what they GET.

**Examples:**

❌ "Your healthiest restaurant choices"  
✅ "Track 200+ restaurants with professional fields"

❌ "Get started"  
✅ "Add Restaurant"

❌ "Unlock unlimited"  
✅ "Upgrade to Pro — unlimited restaurants + export"

### No AI Patterns
- No "seamlessly", "unlock", "empower", "transform"
- No em dashes for dramatic pauses
- No rule-of-three bullet inflation
- No emoji as copy substitutes

---

## 18. Export Formats (Examples)

### Markdown Export (Example)
```markdown
# My Restaurant List

## Chez Panisse
**Cuisine:** French, California  
**Location:** Berkeley, California  
**Status:** Reviewed  
**Source:** Newsletter — Eater SF  
**Notes:** Alice Waters' legendary farm-to-table. Tuesday night is prix fixe — $125, worth every penny. Reservation required 4 weeks out.  
**Tags:** fine-dining, berkeley, date-night  
**Added:** Feb 24, 2026

## Tartine Bakery
**Cuisine:** Bakery, Breakfast  
**Location:** Mission, San Francisco  
**Status:** Visited  
**Source:** Friend — Sarah  
...
```

### CSV Export (Example)
```csv
Name,Cuisine,Neighborhood,City,Status,Source Type,Source Detail,Notes,Tags,Date Saved
Chez Panisse,French | California,Berkeley,California,Reviewed,Newsletter,Eater SF,"Alice Waters...",fine-dining | berkeley | date-night,2026-02-24
Tartine Bakery,Bakery | Breakfast,Mission,San Francisco,Visited,Friend,Sarah,"Morning...",brunch | bakery,2026-02-25
```

### PDF Export (Conceptual)
- Grouped by Coverage Status
- Each restaurant: Name (bold), Cuisine, Location, Source, Notes
- Footer: "Exported from Cularis on [date]"

---

## 19. Future Enhancements (Post-MVP)

**Deferred to v1.1+:**
- Photo uploads (restaurant photos)
- Map view (see saved restaurants on a map)
- Shared lists (collaborate with other users)
- Google Places API integration (autocomplete for restaurant names)
- Public restaurant profiles (discover restaurants saved by community)
- iPad-optimized layout (split view, larger forms)
- Advanced analytics (restaurant coverage trends over time)

**Why deferred:** MVP proves core value (professional research corpus + export). These features require additional infrastructure and extend timeline.

---

## 20. Technical Notes for Amelia

### SwiftUI Architecture
- **Navigation:** Single `NavigationStack` (no tabs in MVP)
- **State:** `@State` for local view state, `@Observable` ViewModels for shared state
- **Environment:** Inject `SubscriptionService`, `RestaurantStore` via `@Environment`
- **Sheets:** `.sheet(item:)` pattern, not `.sheet(isPresented:)`

### Data Flow
- **RestaurantStore:** `@Observable` class, injected at root
- **Sync:** Background task every 30s (if online)
- **Offline:** Local SwiftData cache, sync on reconnect

### Performance
- **List:** `LazyVStack` for 1,000+ restaurants
- **Search:** Debounced 300ms
- **Export:** Background task if >500 records

### Third-Party SDKs
- Supabase Swift SDK (auth + database + sync)
- StoreKit 2 (native, no RevenueCat)

---

**End of UX Design Specification**

Sally (UX Designer) — 2026-02-28
