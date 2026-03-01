# Cularis — Epics & Stories

**Project ID:** restaurant-watchlist-2026-02-24-2332  
**Date:** 2026-02-28  
**Platform:** iOS 18.0+  
**Story Writer:** Bob  
**Total Stories:** 62  
**Estimated Timeline:** 15.5 days (adjusted for Epic 6 & 9 scope expansion)

---

## Epic 1: Foundation & Backend Setup

**Goal:** Establish Supabase backend, SwiftData local cache, and authentication foundation.

**Stories:** 8

---

### Story 1.1: Supabase Project Setup

#### Description
Create Supabase project, configure database schema for `restaurants` table with all professional fields, and set up Row-Level Security policies.

#### Acceptance Criteria
- [ ] Supabase project created at `cularis.supabase.co`
- [ ] `restaurants` table created with schema per Architecture § 2 (id, user_id, name, cuisine_types, neighborhood, city, coverage_status, source_type, source_detail, editorial_notes, tags, date_saved, created_at, updated_at)
- [ ] Indexes created on user_id, date_saved, coverage_status, full-text search
- [ ] RLS policies enabled: users can only read/write own records (`auth.uid() = user_id`)
- [ ] `updated_at` trigger function created and applied

#### Estimated Effort
2 hours

#### Dependencies
None

---

### Story 1.2: SwiftData Restaurant Model

#### Description
Implement SwiftData `@Model` for Restaurant with all fields matching Supabase schema, plus sync metadata (lastSyncedAt, needsSync).

#### Acceptance Criteria
- [ ] `Restaurant.swift` created with `@Model` annotation
- [ ] All fields from Supabase schema represented (matching types: UUID, String, [String], Date)
- [ ] `CoverageStatus` enum: wantToVisit, visited, reviewed, published
- [ ] `SourceType` enum: friend, newsletter, instagram, tiktok, pressTrip, other
- [ ] Sync metadata fields added: lastSyncedAt, needsSync
- [ ] `Codable` conformance for Supabase serialization

#### Estimated Effort
1.5 hours

#### Dependencies
None

---

### Story 1.3: SwiftData ModelContainer Configuration

#### Description
Configure SwiftData `ModelContainer` at app root with Restaurant schema, versioning, and migration strategy.

#### Acceptance Criteria
- [ ] `ModelContainer` initialized in `CularisApp.swift`
- [ ] `modelContainer` injected into environment at root
- [ ] Schema version 1 defined
- [ ] Migration policy set to `.lightweight` (no custom migrations yet)
- [ ] Container persists to shared container (not temporary)

#### Estimated Effort
1 hour

#### Dependencies
- Story 1.2: SwiftData Restaurant model

---

### Story 1.4: Supabase Client Configuration

#### Description
Configure Supabase Swift SDK client with URL and anon key loaded from `.xcconfig` file, implement singleton pattern.

#### Acceptance Criteria
- [ ] `Config.swift` created with static properties for supabaseURL and supabaseAnonKey
- [ ] `.xcconfig` file added (excluded from git) with SUPABASE_URL and SUPABASE_ANON_KEY
- [ ] `Info.plist` reads from xcconfig variables
- [ ] `SupabaseClient` singleton created with URL + key
- [ ] Client accessible via `Config.supabaseClient`

#### Estimated Effort
1 hour

#### Dependencies
- Story 1.1: Supabase project setup

---

### Story 1.5: Authentication Service - Email Sign In

#### Description
Implement `AuthService` with Supabase Auth email/password sign-in and sign-out, store auth tokens in Keychain.

#### Acceptance Criteria
- [ ] `AuthService.swift` created with `@Observable` conformance
- [ ] `signIn(email:password:)` method calls Supabase Auth, stores session token in Keychain
- [ ] `signOut()` method clears Keychain and Supabase session
- [ ] `currentUser` computed property returns Supabase `auth.currentUser`
- [ ] Errors handled: invalid credentials, network error, token expiry
- [ ] Token auto-refresh handled by Supabase SDK

#### Estimated Effort
2 hours

#### Dependencies
- Story 1.4: Supabase client configuration

---

### Story 1.6: Authentication Service - Apple Sign In

#### Description
Add Apple Sign In to `AuthService` using Supabase Auth's Apple provider integration.

#### Acceptance Criteria
- [ ] `signInWithApple()` method implemented using `AuthenticationServices` framework
- [ ] Apple ID credential exchanged for Supabase session via `supabase.auth.signInWithIdToken()`
- [ ] Session token stored in Keychain (same as email auth)
- [ ] Error handling: user cancellation, invalid credential, network error
- [ ] Capability `Sign in with Apple` enabled in Xcode project

#### Estimated Effort
2 hours

#### Dependencies
- Story 1.5: Email sign-in

---

### Story 1.7: RestaurantStore Service - Local CRUD

#### Description
Implement `RestaurantStore` service with local SwiftData CRUD operations (create, read, update, delete) without sync.

#### Acceptance Criteria
- [ ] `RestaurantStore.swift` created with `@Observable` conformance
- [ ] `create(restaurant:)` inserts into SwiftData, sets `needsSync = true`
- [ ] `fetchAll()` returns all restaurants for current user from SwiftData
- [ ] `update(restaurant:)` updates SwiftData record, sets `needsSync = true`
- [ ] `delete(restaurant:)` deletes from SwiftData, sets `needsSync = true` (for sync tombstone)
- [ ] All operations use `ModelContext` injected via initializer

#### Estimated Effort
2 hours

#### Dependencies
- Story 1.2: SwiftData Restaurant model
- Story 1.3: ModelContainer configuration

---

### Story 1.8: SyncService Foundation - Manual Sync

#### Description
Implement `SyncService` with manual sync (`syncNow()`) that pushes local changes to Supabase and pulls server changes.

#### Acceptance Criteria
- [ ] `SyncService.swift` created with `@Observable` conformance
- [ ] `syncNow()` method fetches all local restaurants with `needsSync = true`
- [ ] For each pending change: POST/PATCH/DELETE to Supabase `/restaurants` endpoint
- [ ] On success: set `needsSync = false`, update `lastSyncedAt`
- [ ] Fetch all restaurants from Supabase for current user
- [ ] Compare server vs local via `updated_at` timestamp
- [ ] Apply server changes if server timestamp > local timestamp (last-write-wins)
- [ ] Error handling: network error, auth error, conflict (409)

#### Estimated Effort
3 hours

#### Dependencies
- Story 1.7: RestaurantStore local CRUD
- Story 1.5: Email sign-in (for auth token)

---

## Epic 2: Restaurant CRUD

**Goal:** Implement add, edit, delete, and detail views for restaurant records with full validation.

**Stories:** 8

---

### Story 2.1: Add Restaurant Form - UI Shell

#### Description
Create SwiftUI sheet with navigation bar (Cancel/Save) and empty form container, no fields yet.

#### Acceptance Criteria
- [ ] `RestaurantFormView.swift` created (sheet presentation)
- [ ] Navigation bar with title "Add Restaurant"
- [ ] Cancel button (left) dismisses sheet
- [ ] Save button (right) initially disabled
- [ ] Form container (ScrollView + VStack) ready for fields
- [ ] Sheet presented from Home FAB (+) button

#### Estimated Effort
1 hour

#### Dependencies
None

---

### Story 2.2: Add Restaurant Form - Basic Info Fields

#### Description
Add Name, Cuisine Types, Neighborhood, City fields to form with validation (Name + City required).

#### Acceptance Criteria
- [ ] Name text field (label, placeholder "e.g., Chez Panisse", required)
- [ ] Cuisine Types multi-select chips (wrap layout, 10 options: Italian, French, Japanese, Mexican, American, Mediterranean, Thai, Indian, Chinese, Other)
- [ ] Neighborhood text field (optional, placeholder "e.g., North Beach")
- [ ] City text field (required, placeholder "e.g., San Francisco")
- [ ] Save button enabled only when Name AND City non-empty
- [ ] Inline error (red caption) if user taps Save without required fields

#### Estimated Effort
2 hours

#### Dependencies
- Story 2.1: Form UI shell

---

### Story 2.3: Add Restaurant Form - Coverage & Source Fields

#### Description
Add Coverage Status segmented control and Source Type/Detail fields to form.

#### Acceptance Criteria
- [ ] Coverage Status segmented control (4 options: Want to Visit (default), Visited, Reviewed, Published)
- [ ] Source Type picker (Friend, Newsletter, Instagram, TikTok, Press Trip, Other)
- [ ] Source Detail text field (conditional label: "Friend's Name" / "Publication Name" / "@handle" / "Details")
- [ ] Source Detail appears only when Source Type is selected

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 2.2: Basic info fields

---

### Story 2.4: Add Restaurant Form - Notes & Tags Fields

#### Description
Add Editorial Notes multi-line editor and Tags comma-separated text field to form.

#### Acceptance Criteria
- [ ] Editorial Notes text editor (label "Notes", placeholder "Why you saved this, what to try...", min height 100pt, expands to fit content)
- [ ] Tags text field (label "Tags", placeholder "Comma-separated, e.g., brunch, date-night, cheap-eats")
- [ ] Helper text below Tags: "Separate tags with commas" (caption, muted)
- [ ] Keyboard handling: form scrolls to keep active field visible

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 2.3: Coverage & source fields

---

### Story 2.5: Add Restaurant Form - Save Logic

#### Description
Wire Save button to RestaurantStore `create()`, dismiss sheet on success, show alert on error.

#### Acceptance Criteria
- [ ] Save button calls `RestaurantFormViewModel.save()`
- [ ] ViewModel creates Restaurant model from form fields
- [ ] ViewModel calls `RestaurantStore.create(restaurant)`
- [ ] On success: dismiss sheet with animation
- [ ] On error: show alert with error message, keep sheet open
- [ ] Loading state: Save button shows spinner, Cancel disabled
- [ ] Haptic feedback: medium impact on successful save

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 2.4: Notes & tags fields
- Story 1.7: RestaurantStore local CRUD

---

### Story 2.6: Edit Restaurant Form

#### Description
Create Edit mode for RestaurantFormView (same form, pre-populated with existing restaurant data).

#### Acceptance Criteria
- [ ] `RestaurantFormView` accepts optional `restaurant` parameter
- [ ] If restaurant provided: title = "Edit Restaurant", fields pre-populated
- [ ] If restaurant nil: title = "Add Restaurant", fields empty (existing behavior)
- [ ] Save button updates existing restaurant via `RestaurantStore.update()`
- [ ] Form dismisses on successful update
- [ ] Error handling: show alert on update failure

#### Estimated Effort
1 hour

#### Dependencies
- Story 2.5: Save logic

---

### Story 2.7: Restaurant Detail View

#### Description
Create read-only detail screen showing all restaurant fields with Edit/Share/Delete actions.

#### Acceptance Criteria
- [ ] `RestaurantDetailView.swift` created (full-screen push navigation)
- [ ] Navigation bar: restaurant name as title, Back button (left), Edit button (right), Share button (right)
- [ ] Content: 6 cards (Basic Info, Coverage, Source, Notes, Tags, Metadata)
- [ ] Cuisine chips displayed (primary background, white text, read-only)
- [ ] Status badge with icon + text (color per status)
- [ ] Source icon + type + detail text
- [ ] Editorial notes displayed (full text, body font)
- [ ] Tags chips displayed (border style, read-only)
- [ ] Metadata: Date Saved + Last Updated (caption, muted)
- [ ] Delete button (bottom, destructive style, full-width)

#### Estimated Effort
2 hours

#### Dependencies
- Story 1.2: SwiftData Restaurant model

---

### Story 2.8: Restaurant Delete with Confirmation

#### Description
Implement delete confirmation alert and delete action in RestaurantDetailView and Home list swipe action.

#### Acceptance Criteria
- [ ] Delete button tap shows alert: "Delete [restaurant name]?" / "This can't be undone" / Cancel / Delete (destructive)
- [ ] Confirm delete calls `RestaurantStore.delete()`
- [ ] On success: fade out detail view, pop navigation, show success toast
- [ ] On error: show error alert, keep detail view open
- [ ] Home list swipe-to-delete shows same confirmation alert
- [ ] Haptic feedback: warning on delete tap, success on confirm

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 2.7: Restaurant detail view
- Story 1.7: RestaurantStore delete method

---

## Epic 3: Search & Filtering

**Goal:** Full-text search, multi-criteria filtering, and sort options for restaurant list.

**Stories:** 8

---

### Story 3.1: Search Bar UI

#### Description
Add search bar to Home screen below navigation bar with real-time input handling.

#### Acceptance Criteria
- [ ] Search bar added below nav bar (rounded, light gray background)
- [ ] Placeholder: "Search restaurants, cuisine, notes..."
- [ ] Magnifying glass icon (left, 15pt, muted)
- [ ] Clear button (right, appears when text entered)
- [ ] Search field binds to HomeViewModel `searchText` property
- [ ] Keyboard: search type, return key = "Search"

#### Estimated Effort
1 hour

#### Dependencies
None

---

### Story 3.2: Full-Text Search - Local SwiftData

#### Description
Implement local full-text search across restaurant name, editorial notes, and tags with debouncing.

#### Acceptance Criteria
- [ ] HomeViewModel `searchText` triggers search with 300ms debounce
- [ ] Search query filters restaurants where name, editorialNotes, or tags contain search text (case-insensitive)
- [ ] Search results update in real-time as user types
- [ ] Empty search text shows all restaurants (no filtering)
- [ ] Search runs on background thread, updates UI on main thread

#### Estimated Effort
2 hours

#### Dependencies
- Story 3.1: Search bar UI
- Story 1.7: RestaurantStore fetch method

---

### Story 3.3: Filter Button & Active Count Badge

#### Description
Add Filter button to Home toolbar with badge showing active filter count.

#### Acceptance Criteria
- [ ] Filter button added to toolbar (icon: `line.3.horizontal.decrease.circle`, label: "Filter")
- [ ] Badge shows count of active filters (e.g., "3") when filters applied
- [ ] Badge hidden when no filters active
- [ ] Tap filter button opens FilterSheet (§ 7 UX Design)
- [ ] Haptic: selection feedback on tap

#### Estimated Effort
1 hour

#### Dependencies
None

---

### Story 3.4: Filter Sheet - UI & Coverage Status Filter

#### Description
Create FilterSheet with Coverage Status multi-select checkboxes.

#### Acceptance Criteria
- [ ] `FilterSheet.swift` created (sheet, medium detent)
- [ ] Navigation bar: title "Filter Restaurants", "Clear All" button (right)
- [ ] Section "Coverage Status" with checkboxes: All (default), Want to Visit, Visited, Reviewed, Published
- [ ] Checkbox style: `checkmark.circle.fill` (checked, primary), `circle` (unchecked, muted)
- [ ] Selecting "All" deselects all others; selecting any other deselects "All"
- [ ] "Clear All" resets all filters to "All"
- [ ] "Apply Filters" button (bottom, full-width, primary) dismisses sheet

#### Estimated Effort
2 hours

#### Dependencies
- Story 3.3: Filter button

---

### Story 3.5: Filter Sheet - Cuisine, City, Source, Tags Filters

#### Description
Add Cuisine Type, City, Source Type, and Tags filter sections to FilterSheet with dynamic lists.

#### Acceptance Criteria
- [ ] Section "Cuisine Type": checkboxes for All + 10 cuisine options (same as Add form)
- [ ] Section "City": checkboxes for All + user's saved cities (fetched from RestaurantStore)
- [ ] Section "Source Type": checkboxes for All + 6 source types
- [ ] Section "Tags": checkboxes for All + user's tags (fetched from RestaurantStore)
- [ ] All sections follow same checkbox behavior (All vs specific selections)
- [ ] Sections scroll vertically within sheet

#### Estimated Effort
2 hours

#### Dependencies
- Story 3.4: Filter sheet UI & coverage status

---

### Story 3.6: Apply Filters to Home List

#### Description
Wire FilterSheet selections to HomeViewModel, filter restaurant list on Apply.

#### Acceptance Criteria
- [ ] HomeViewModel `activeFilters` property stores filter state (RestaurantFilters struct)
- [ ] "Apply Filters" updates HomeViewModel filters, dismisses sheet
- [ ] Home list re-filters restaurants matching all active filters (AND logic)
- [ ] Filter badge count updates based on number of active non-"All" selections
- [ ] Cross-fade animation (0.15s) when filter results update

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 3.5: All filter sections
- Story 3.2: Search implementation (both search + filter apply together)

---

### Story 3.7: Sort Options

#### Description
Add Sort button to Home toolbar with action sheet for sort options.

#### Acceptance Criteria
- [ ] Sort button added to toolbar (icon: `arrow.up.arrow.down`, label: current sort)
- [ ] Tap sort button opens action sheet with 5 options: Date Saved (Newest), Date Saved (Oldest), Name (A-Z), Name (Z-A), Coverage Status
- [ ] Selected option has checkmark
- [ ] Selecting option dismisses action sheet, updates HomeViewModel `sortOption`
- [ ] Home list re-sorts with animation
- [ ] Haptic: selection feedback on option tap

#### Estimated Effort
1.5 hours

#### Dependencies
None

---

### Story 3.8: Empty States - No Results

#### Description
Show empty state when search/filter returns zero results.

#### Acceptance Criteria
- [ ] Empty state appears when `filteredRestaurants.isEmpty` after search/filter
- [ ] Icon: `magnifyingglass` (48pt, muted, centered)
- [ ] Headline: "No restaurants found" (20pt, Semibold)
- [ ] Body: "Try adjusting your filters or search terms" (15pt, secondary)
- [ ] "Clear Filters" button appears if filters are active
- [ ] Tapping "Clear Filters" resets filters, dismisses empty state
- [ ] Empty state fades in (0.2s)

#### Estimated Effort
1 hour

#### Dependencies
- Story 3.6: Apply filters

---

## Epic 4: Source Attribution

**Goal:** Track and display source attribution for each restaurant.

**Stories:** 4

---

### Story 4.1: Source Type Picker in Add/Edit Form

#### Description
Implement Source Type picker in RestaurantFormView (already spec'd in Epic 2, but detailed here).

#### Acceptance Criteria
- [ ] Source Type picker displays 6 options: Friend, Newsletter, Instagram, TikTok, Press Trip, Other
- [ ] Picker style: menu picker with disclosure indicator
- [ ] Default: no selection (placeholder "Select source...")
- [ ] Selection updates form state

#### Estimated Effort
1 hour

#### Dependencies
- Story 2.3: Coverage & source fields (this refines that story)

---

### Story 4.2: Source Detail Conditional Text Field

#### Description
Show Source Detail text field with context-aware placeholder based on Source Type selection.

#### Acceptance Criteria
- [ ] Source Detail text field appears only when Source Type is selected
- [ ] Placeholder updates based on Source Type:
  - Friend: "Friend's Name"
  - Newsletter: "Publication Name"
  - Instagram/TikTok: "@handle"
  - Press Trip: "Event Name"
  - Other: "Details"
- [ ] Text field hidden when Source Type is nil

#### Estimated Effort
1 hour

#### Dependencies
- Story 4.1: Source type picker

---

### Story 4.3: Source Icon Display in Home List

#### Description
Show source type icon in trailing position of Home list rows.

#### Acceptance Criteria
- [ ] RestaurantRow displays source icon (14pt, tertiary color) if sourceType is non-nil
- [ ] Icon mapping:
  - Friend: `person.fill`
  - Newsletter: `envelope.fill`
  - Instagram/TikTok: `camera.fill`
  - Press Trip: `airplane`
  - Other: `ellipsis.circle`
- [ ] Icon hidden if sourceType is nil
- [ ] Icon positioned right of status badge

#### Estimated Effort
1 hour

#### Dependencies
- Story 2.1: Home list (this adds to it)

---

### Story 4.4: Filter by Source Type

#### Description
Enable filtering by Source Type in FilterSheet (already spec'd in Epic 3, validation here).

#### Acceptance Criteria
- [ ] Filter by Source Type applies correctly (AND with other filters)
- [ ] Restaurants with nil sourceType match "All" but not specific source selections
- [ ] Filter badge count includes source filter if active

#### Estimated Effort
1 hour

#### Dependencies
- Story 3.5: Source filter section
- Story 4.1: Source type picker

---

## Epic 5: Export

**Goal:** Markdown, CSV, PDF export with field selection and Pro gate.

**Stories:** 6

---

### Story 5.1: Export Sheet UI

#### Description
Create ExportSheet with format picker and field selection checkboxes.

#### Acceptance Criteria
- [ ] `ExportSheet.swift` created (sheet, medium detent)
- [ ] Navigation bar: title "Export Restaurants", Cancel button
- [ ] Section "Export Format": segmented control (Markdown, CSV, PDF)
- [ ] Section "Include Fields": checkboxes for 10 fields (Restaurant Name disabled/always on, others toggleable)
- [ ] "Share Export" button (bottom, full-width, primary)

#### Estimated Effort
1.5 hours

#### Dependencies
None

---

### Story 5.2: Markdown Export Generator

#### Description
Implement `ExportService.exportMarkdown()` method per Architecture § 5.8.

#### Acceptance Criteria
- [ ] `ExportServiceImpl.swift` created with `ExportService` protocol conformance
- [ ] `exportMarkdown()` generates Markdown string from filtered restaurant list
- [ ] Format: `## [Name]\n**Field:** Value` per UX Design § 18
- [ ] Only selected fields included
- [ ] Header: title, export date, total record count
- [ ] Returns String ready for clipboard or share sheet

#### Estimated Effort
2 hours

#### Dependencies
None

---

### Story 5.3: CSV Export Generator

#### Description
Implement `ExportService.exportCSV()` method with RFC 4180 escaping.

#### Acceptance Criteria
- [ ] `exportCSV()` generates CSV string from filtered restaurant list
- [ ] Header row includes selected field names
- [ ] Data rows: each restaurant as one row
- [ ] Escaping: commas → wrap in quotes, quotes → double quotes, newlines → wrap in quotes
- [ ] Array fields (cuisine, tags): pipe-separated `Italian | French`
- [ ] Returns String ready for share sheet

#### Estimated Effort
2 hours

#### Dependencies
None

---

### Story 5.4: PDF Export Generator

#### Description
Implement `ExportService.exportPDF()` method using PDFKit on main thread.

#### Acceptance Criteria
- [ ] `exportPDF()` generates PDF Data from filtered restaurant list
- [ ] A4 page size (595 x 842 pt)
- [ ] Content: restaurant name (bold, 18pt), fields (regular, 12pt), separator lines
- [ ] Multi-page: new page when yOffset exceeds height - 100pt
- [ ] Editorial notes: text wrapping (boundingRect)
- [ ] Returns Data ready for share sheet
- [ ] Error: throw `.tooManyRecords` if >1,000 restaurants (memory limit)

#### Estimated Effort
3 hours

#### Dependencies
None

---

### Story 5.5: Export Share Sheet Integration

#### Description
Wire "Share Export" button to generate export and present iOS share sheet.

#### Acceptance Criteria
- [ ] ExportViewModel calls appropriate ExportService method based on selected format
- [ ] Loading state: "Share Export" button shows spinner, sheet disabled
- [ ] On success: present UIActivityViewController with generated data
- [ ] On error: show alert with error message
- [ ] Markdown/CSV: share as .md / .csv file via temporary URL
- [ ] PDF: share as .pdf file via temporary URL
- [ ] Haptic: medium impact on successful export

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 5.2: Markdown generator
- Story 5.3: CSV generator
- Story 5.4: PDF generator

---

### Story 5.6: Pro Gate on Export

#### Description
Show Pro gate overlay in ExportSheet if user is on Free tier.

#### Acceptance Criteria
- [ ] ExportSheet checks `PaywallService.hasPro` on appear
- [ ] If Free tier: overlay with blur background, lock icon, "Export Requires Pro" message, "Upgrade to Pro" button
- [ ] Tapping "Upgrade to Pro" dismisses ExportSheet, opens PaywallView
- [ ] If Pro tier: no overlay, export functions normally
- [ ] Gate appears instantly (no flash of content)

#### Estimated Effort
1 hour

#### Dependencies
- Story 5.1: Export sheet UI
- Story 7.4: PaywallService (forward dependency, can mock for now)

---

## Epic 6: Bulk Operations

**Goal:** Multi-select mode, batch tag/status/delete operations with error handling and progress indicators.

**Stories:** 6 (adjusted from 4 per readiness feedback)

---

### Story 6.1: Multi-Select UI Mode

#### Description
Add multi-select mode to Home list with checkbox selection, "Select All", and clear selection.

#### Acceptance Criteria
- [ ] SelectionManager service created (`@Observable`, injected via environment)
- [ ] "Select" button added to Home toolbar (replaces sort button when active)
- [ ] Tapping "Select" enters selection mode: checkboxes appear on left of each row
- [ ] Tapping row in selection mode toggles checkbox (no navigation)
- [ ] "Select All" button appears in toolbar when in selection mode
- [ ] "Cancel" button exits selection mode, clears selections
- [ ] Toolbar shows selected count: "3 selected"

#### Estimated Effort
2 hours

#### Dependencies
None

---

### Story 6.2: Batch Tag Application API + UI

#### Description
Implement batch tag addition via BulkOperationsService with UI picker for tag selection.

#### Acceptance Criteria
- [ ] "Add Tags" button appears in toolbar when restaurants are selected
- [ ] Tapping "Add Tags" opens sheet with tag input field (comma-separated) + "Apply" button
- [ ] "Apply" calls `BulkOperationsService.addTags(tags, to: selectedRestaurants)`
- [ ] BulkOperationsService executes in parallel (TaskGroup per Architecture § 5.6)
- [ ] On success: dismiss sheet, clear selection, show success toast
- [ ] On error: show error alert with retry option

#### Estimated Effort
2 hours

#### Dependencies
- Story 6.1: Multi-select UI mode

---

### Story 6.3: Batch Status Update API + UI

#### Description
Implement batch status change via BulkOperationsService with segmented control picker.

#### Acceptance Criteria
- [ ] "Change Status" button appears in toolbar when restaurants are selected
- [ ] Tapping "Change Status" opens action sheet with 4 status options
- [ ] Selecting status calls `BulkOperationsService.changeStatus(selectedRestaurants, to: status)`
- [ ] BulkOperationsService executes sequentially (for-loop per Architecture § 5.6)
- [ ] On success: dismiss sheet, clear selection, show success toast
- [ ] On error: show error alert with retry option

#### Estimated Effort
2 hours

#### Dependencies
- Story 6.1: Multi-select UI mode

---

### Story 6.4: Batch Delete API + UI

#### Description
Implement batch delete via BulkOperationsService with confirmation alert.

#### Acceptance Criteria
- [ ] "Delete" button appears in toolbar when restaurants are selected (destructive color)
- [ ] Tapping "Delete" shows alert: "Delete [N] restaurants?" / "This can't be undone" / Cancel / Delete
- [ ] Confirm calls `BulkOperationsService.delete(selectedRestaurants)`
- [ ] BulkOperationsService executes sequentially (no rollback per Architecture § 5.6)
- [ ] On success: clear selection, show success toast
- [ ] On error: show error alert with retry option
- [ ] Haptic: warning on delete tap, success on confirm

#### Estimated Effort
2 hours

#### Dependencies
- Story 6.1: Multi-select UI mode

---

### Story 6.5: Error Handling for Partial Failures

#### Description
Show partial failure UI when some bulk operations fail, with list of failed records and retry option.

#### Acceptance Criteria
- [ ] BulkOperationsService throws `.partialFailure(failedIds: [UUID])` when any operations fail
- [ ] Alert shows: "[N] of [M] operations failed. Successfully updated [S] records."
- [ ] Alert buttons: "View Failed Records" / "Retry Failed" / "OK"
- [ ] "View Failed Records" navigates to filtered view showing only failed restaurants
- [ ] "Retry Failed" re-attempts only failed operations
- [ ] "OK" dismisses alert, clears selection

#### Estimated Effort
2 hours

#### Dependencies
- Story 6.2: Batch tag
- Story 6.3: Batch status
- Story 6.4: Batch delete

---

### Story 6.6: Progress Indicators

#### Description
Show progress UI for bulk operations: spinner for 1-10 records, progress bar for 11-100, modal for 100+.

#### Acceptance Criteria
- [ ] BulkOperationsService publishes `progress` property (BulkProgress struct: total, completed, percentComplete)
- [ ] 1-10 records: spinner overlay above list
- [ ] 11-100 records: linear progress bar above list (updates every 5 records)
- [ ] 100+ records: full-screen modal with percentage + "Cancel" button
- [ ] Progress updates in real-time as operations complete
- [ ] "Cancel" button calls `BulkOperationsService.cancel()`, stops remaining operations

#### Estimated Effort
2 hours

#### Dependencies
- Story 6.2: Batch tag
- Story 6.3: Batch status
- Story 6.4: Batch delete

---

## Epic 7: Onboarding & Paywall

**Goal:** 3-screen onboarding flow, paywall with 3 tiers, StoreKit 2 integration, Pro gate logic.

**Stories:** 6

---

### Story 7.1: Onboarding WHY Screen

#### Description
Create first onboarding screen with value proposition per UX Design § 4.

#### Acceptance Criteria
- [ ] `OnboardingView.swift` created with TabView (horizontal pagination)
- [ ] Screen 1: app icon (120×120pt, centered), headline, 3 bullet points, "Get Started" button
- [ ] Copy: "Your Professional Restaurant Research Corpus" / bullets per UX Design § 4
- [ ] "Skip" button (top-right) jumps to paywall screen
- [ ] Page indicator: 3 dots, first filled (primary color)
- [ ] Fade-in animation on appear (0.4s, easeOut)
- [ ] Haptic: medium impact on "Get Started" tap

#### Estimated Effort
1.5 hours

#### Dependencies
None

---

### Story 7.2: Onboarding HOW Screen

#### Description
Create second onboarding screen with 1-2-3 action model per UX Design § 4.

#### Acceptance Criteria
- [ ] Screen 2: headline "Here's How It Works", 3 steps (number badge + icon + action + detail)
- [ ] Copy: Save / Filter / Export per UX Design § 4
- [ ] "Continue" button advances to paywall screen
- [ ] "Skip" button (top-right) jumps to paywall screen
- [ ] Page indicator: 3 dots, second filled

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 7.1: Onboarding WHY screen

---

### Story 7.3: Paywall UI

#### Description
Create paywall screen with 3 tiers, Annual pre-selected, per UX Design § 9.

#### Acceptance Criteria
- [ ] Screen 3: app icon, headline, benefits (4 checkmarks), 3 tier cards
- [ ] Tier cards: Annual (hero, "Best Value" badge), Monthly, Weekly
- [ ] Annual pre-selected (primary border, checkmark)
- [ ] Tapping tier deselects current, selects tapped (animation: scale 1.02)
- [ ] "Subscribe" button (full-width, primary)
- [ ] Footer: "Restore Purchases" button, disclosure text, Privacy/Terms links
- [ ] "Continue with Free" button (soft gate, tertiary) if gate allows
- [ ] Haptic: selection on tier tap, medium impact on subscribe tap

#### Estimated Effort
2 hours

#### Dependencies
None

---

### Story 7.4: PaywallService - StoreKit 2 Integration

#### Description
Implement `PaywallService` with StoreKit 2 product loading, purchase, and entitlement checking.

#### Acceptance Criteria
- [ ] `PaywallService.swift` created with `@Observable` conformance
- [ ] `loadProducts()` calls `Product.products(for: productIDs)`, stores in `availableProducts`
- [ ] `purchase(product:)` calls `product.purchase()`, handles purchase result
- [ ] `checkEntitlements()` iterates `Transaction.currentEntitlements`, sets `hasPro = true` if valid subscription found
- [ ] `restorePurchases()` calls `checkEntitlements()` (StoreKit 2 auto-restores via currentEntitlements)
- [ ] Product IDs: `com.kellyclaudeai.cularis.weekly`, `.monthly`, `.annual`
- [ ] Error handling: purchase cancelled, network error, invalid product ID

#### Estimated Effort
3 hours

#### Dependencies
None

---

### Story 7.5: Paywall Purchase Flow

#### Description
Wire "Subscribe" button to PaywallService, handle success/failure states.

#### Acceptance Criteria
- [ ] Subscribe button calls `PaywallService.purchase(selectedProduct)`
- [ ] Loading state: button shows "Subscribing..." + spinner, tier cards disabled
- [ ] On success: dismiss paywall, show success toast, navigate to Home
- [ ] On failure: show alert with error message, keep paywall open
- [ ] On cancellation: no alert, keep paywall open
- [ ] Restore Purchases button calls `PaywallService.restorePurchases()`
- [ ] On restore success: dismiss paywall
- [ ] On restore failure: alert "No purchases found"

#### Estimated Effort
2 hours

#### Dependencies
- Story 7.3: Paywall UI
- Story 7.4: PaywallService

---

### Story 7.6: Pro Gate Logic - Record Count & Export

#### Description
Implement Pro gates: block 51st restaurant creation, block export feature if Free tier.

#### Acceptance Criteria
- [ ] RestaurantStore checks `PaywallService.hasPro` before creating restaurant
- [ ] If Free tier AND restaurant count >= 50: throw error, show paywall
- [ ] Add Restaurant form shows paywall if gate triggered
- [ ] ExportSheet checks `hasPro` on appear: if False, show Pro gate overlay (Story 5.6)
- [ ] Settings screen shows current tier: "Free (50 restaurants)" or "Pro — Annual"
- [ ] "Upgrade to Pro" CTA visible in Settings at all times (even if Pro — shows "Manage Subscription")

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 7.4: PaywallService
- Story 5.6: Pro gate on export

---

## Epic 8: Settings & Account

**Goal:** Settings screen with account management, subscription management, export defaults, and about section.

**Stories:** 4

---

### Story 8.1: Settings Screen UI

#### Description
Create Settings screen with grouped list layout per UX Design § 10.

#### Acceptance Criteria
- [ ] `SettingsView.swift` created (NavigationStack push from Home)
- [ ] Navigation bar: title "Settings" (large title)
- [ ] Section 1: Account (email read-only, Sign Out destructive button)
- [ ] Section 2: Subscription (current tier, Manage Subscription link, Restore Purchases)
- [ ] Section 3: Export Defaults (Default Format picker, Default Fields link) — Pro only
- [ ] Section 4: About (Version read-only, Privacy Policy link, Terms link, Contact Support link)

#### Estimated Effort
2 hours

#### Dependencies
None

---

### Story 8.2: Sign Out Flow

#### Description
Implement sign-out confirmation and cleanup.

#### Acceptance Criteria
- [ ] Tapping "Sign Out" shows alert: "Sign out?" / "You'll lose access to Pro features until you sign back in" / Cancel / Sign Out
- [ ] Confirm calls `AuthService.signOut()`
- [ ] On success: clear local SwiftData (all restaurants deleted), navigate to onboarding
- [ ] On failure: show error alert
- [ ] Haptic: warning on sign out tap, success on confirm

#### Estimated Effort
1 hour

#### Dependencies
- Story 8.1: Settings screen UI
- Story 1.5: AuthService sign-out method

---

### Story 8.3: Subscription Management Links

#### Description
Wire Manage Subscription and Restore Purchases buttons to StoreKit/App Store.

#### Acceptance Criteria
- [ ] "Manage Subscription" taps opens App Store subscriptions deeplink: `https://apps.apple.com/account/subscriptions`
- [ ] "Restore Purchases" taps calls `PaywallService.restorePurchases()`
- [ ] On restore success: show success toast, update current tier display
- [ ] On restore failure: show alert "No purchases found"
- [ ] Current tier row shows: "Free (50 restaurants)" or "Pro — Annual (renews Mar 1, 2026)"

#### Estimated Effort
1 hour

#### Dependencies
- Story 8.1: Settings screen UI
- Story 7.4: PaywallService restore method

---

### Story 8.4: Export Defaults Configuration (Pro Only)

#### Description
Add Export Defaults section to Settings for Pro users to set default format and fields.

#### Acceptance Criteria
- [ ] "Default Format" row opens picker: Markdown / CSV / PDF
- [ ] Selection saved to UserDefaults, pre-selects format in ExportSheet
- [ ] "Default Fields" row opens sheet with field checkboxes
- [ ] Selection saved to UserDefaults, pre-checks fields in ExportSheet
- [ ] Section hidden if Free tier user
- [ ] Changes apply immediately to ExportSheet

#### Estimated Effort
2 hours

#### Dependencies
- Story 8.1: Settings screen UI
- Story 5.1: Export sheet UI

---

## Epic 9: Sync & Offline

**Goal:** Background sync, Realtime subscription, offline mode, conflict resolution, connection handling.

**Stories:** 6 (adjusted from 4 per readiness feedback)

---

### Story 9.1: SwiftData Local Cache Setup

#### Description
Ensure SwiftData persistence is configured for offline mode with data models and local-first CRUD.

#### Acceptance Criteria
- [ ] SwiftData `ModelContainer` persists to shared container (not in-memory)
- [ ] Restaurant model includes sync metadata: `lastSyncedAt`, `needsSync`
- [ ] RestaurantStore CRUD operations write to SwiftData immediately (optimistic updates)
- [ ] All operations set `needsSync = true` for pending sync
- [ ] Fetch operations query SwiftData (not Supabase) for instant UI

#### Estimated Effort
1 hour

#### Dependencies
- Story 1.2: SwiftData Restaurant model
- Story 1.7: RestaurantStore local CRUD

---

### Story 9.2: Background Sync Every 30s

#### Description
Implement background sync task via SyncService that runs every 30 seconds when online.

#### Acceptance Criteria
- [ ] `SyncService.startBackgroundSync()` starts Timer (30s interval)
- [ ] Timer calls `syncNow()` every 30s
- [ ] Sync only runs if online (check network reachability)
- [ ] Sync runs in background (non-blocking, async)
- [ ] `stopBackgroundSync()` cancels timer
- [ ] Timer starts on app launch after auth success
- [ ] Timer stops on app background (restarts on foreground)

#### Estimated Effort
2 hours

#### Dependencies
- Story 1.8: SyncService manual sync

---

### Story 9.3: Realtime Subscription Setup

#### Description
Implement RealtimeService with Supabase Realtime channel subscription for INSERT/UPDATE/DELETE events.

#### Acceptance Criteria
- [ ] `RealtimeService.swift` created per Architecture § 5.7
- [ ] `connect(userId:)` subscribes to Supabase Realtime channel `restaurants:{userId}`
- [ ] `onInsert` handler: insert new restaurant into SwiftData if not exists
- [ ] `onUpdate` handler: update SwiftData restaurant if server timestamp > local
- [ ] `onDelete` handler: delete SwiftData restaurant
- [ ] `disconnect()` unsubscribes channel
- [ ] Connection started by SyncService after auth success

#### Estimated Effort
3 hours

#### Dependencies
- Story 1.8: SyncService (Realtime integrates here)

---

### Story 9.4: Conflict Resolution

#### Description
Implement last-write-wins conflict resolution using `updated_at` timestamp comparison.

#### Acceptance Criteria
- [ ] When Realtime UPDATE event received: compare `restaurant.updatedAt` (server) vs `existing.updatedAt` (local)
- [ ] If server timestamp > local: apply server changes to SwiftData, set `needsSync = false`
- [ ] If local timestamp > server: ignore event (local change will sync via SyncService)
- [ ] If timestamps equal: skip (already synced, deduplication)
- [ ] Edge case: user edits offline, reconnects, receives Realtime event → local change syncs first, server event ignored

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 9.3: Realtime subscription

---

### Story 9.5: Connection Error Handling

#### Description
Implement auto-retry on network drop and manual reconnect option in Settings.

#### Acceptance Criteria
- [ ] RealtimeService tracks `connectionState`: disconnected, connecting, connected, error
- [ ] On connection error: set state to `.error`, retry after 5 seconds
- [ ] Max 3 auto-retries, then stop (user can manually retry)
- [ ] Settings screen shows connection status: "Connected" / "Offline" / "Error"
- [ ] "Reconnect" button in Settings when state is `.error` or `.disconnected`
- [ ] Tapping "Reconnect" calls `RealtimeService.connect(userId)`
- [ ] Network drop: auto-retry, no user action required (unless retries exhausted)

#### Estimated Effort
2 hours

#### Dependencies
- Story 9.3: Realtime subscription

---

### Story 9.6: Offline Mode UI

#### Description
Show offline banner when connection is lost, indicate queued changes, hide banner when reconnected.

#### Acceptance Criteria
- [ ] Offline banner appears at top of Home screen when `connectionState = .disconnected` or `.error`
- [ ] Banner text: "Offline — changes will sync when reconnected"
- [ ] Banner background: muted yellow (warning color)
- [ ] Banner shows "N changes pending" if `needsSync = true` for any restaurants
- [ ] Banner dismisses automatically when `connectionState = .connected`
- [ ] Banner includes "Retry" button if state is `.error`
- [ ] Banner slides in/out with animation (0.3s)

#### Estimated Effort
1.5 hours

#### Dependencies
- Story 9.5: Connection error handling

---

## Epic 10: Polish & Performance

**Goal:** Loading states, error handling, empty states, performance testing for 1,000+ records.

**Stories:** 4

---

### Story 10.1: Loading States - Skeleton Screens

#### Description
Add skeleton loading states to Home list, Detail view, and Settings while data loads.

#### Acceptance Criteria
- [ ] Home list: 3 skeleton rows (animated shimmer, 0.8s loop) while `isLoading = true`
- [ ] Restaurant detail: skeleton cards (same shimmer) while loading
- [ ] Settings: skeleton rows while loading subscription status
- [ ] Skeleton rows match layout of real rows (same height, spacing)
- [ ] Skeleton disappears with fade-out (0.2s) when data loads

#### Estimated Effort
2 hours

#### Dependencies
None

---

### Story 10.2: Error Handling - Network & Auth Errors

#### Description
Show error alerts/banners for network failures, auth token expiry, and Supabase errors.

#### Acceptance Criteria
- [ ] Network error (offline): show banner "No internet connection" (muted red)
- [ ] Auth token expired: auto-refresh via Supabase SDK, on failure show "Session expired — please sign in again"
- [ ] Supabase RLS error (403): show "You don't have permission to access this resource"
- [ ] Supabase error (500): show "Something went wrong — please try again later"
- [ ] All errors include "Retry" button where applicable
- [ ] Errors logged to console (not sent to analytics in MVP)

#### Estimated Effort
2 hours

#### Dependencies
None

---

### Story 10.3: Empty States - Zero Restaurants

#### Description
Show empty state in Home list when user has zero restaurants saved.

#### Acceptance Criteria
- [ ] Empty state appears when `restaurants.isEmpty` AND not loading
- [ ] Icon: `fork.knife` (48pt, muted, centered)
- [ ] Headline: "No restaurants yet" (20pt, Semibold)
- [ ] Body: "Tap + to add your first spot" (15pt, secondary)
- [ ] Empty state fades in (0.3s)
- [ ] Empty state disappears when first restaurant is added

#### Estimated Effort
1 hour

#### Dependencies
None

---

### Story 10.4: Performance Testing - 1,000+ Records

#### Description
Test app performance with 1,000+ restaurant records: list scrolling, search, filter, export.

#### Acceptance Criteria
- [ ] Generate 1,000 test restaurants via debug script
- [ ] Home list scrolling: 60fps (no jank) verified via Xcode Instruments
- [ ] Search results: < 200ms response time
- [ ] Filter apply: < 300ms to update list
- [ ] Export 1,000 records (Markdown): < 2 seconds
- [ ] Export 1,000 records (CSV): < 2 seconds
- [ ] Export 1,000 records (PDF): < 5 seconds (or show "too many records" error if >1,000)
- [ ] No memory leaks (verified via Xcode Instruments)

#### Estimated Effort
2 hours

#### Dependencies
All prior stories (full app implementation required)

---

## Summary

**Total Stories:** 62  
**Adjusted Timeline:** 15.5 days

**Epic Breakdown:**
- Epic 1: Foundation (8 stories) — 2 days
- Epic 2: Restaurant CRUD (8 stories) — 2 days
- Epic 3: Search & Filtering (8 stories) — 2 days
- Epic 4: Source Attribution (4 stories) — 1 day
- Epic 5: Export (6 stories) — 1.5 days
- Epic 6: Bulk Operations (6 stories) — 2 days
- Epic 7: Onboarding & Paywall (6 stories) — 2 days
- Epic 8: Settings & Account (4 stories) — 1 day
- Epic 9: Sync & Offline (6 stories) — 2 days
- Epic 10: Polish & Performance (4 stories) — 1.5 days

**Changes from PRD estimate (56 → 62 stories):**
- Epic 6: +2 stories (added Story 6.5 error handling, Story 6.6 progress indicators)
- Epic 9: +2 stories (split sync implementation into more granular stories per readiness feedback)

**Critical Path Dependencies:**
- Epic 1 must complete before Epic 2 (foundation before CRUD)
- Epic 2 before Epic 3 (need restaurants to search/filter)
- Epic 7 before Epic 5/6 (Pro gate depends on PaywallService)
- Epic 9 builds on Epic 1 (sync requires RestaurantStore + auth)

---

**Next Phase:** Test Phase (Phase 3) — 5 gates per BMAD factory protocol

**Readiness Checklist:**
- [x] PRD complete (`prd.md`)
- [x] Architecture complete (`architecture.md`)
- [x] UX Design complete (`ux-design.md`)
- [x] Epics complete (`epics.md`) — **YOU ARE HERE**
- [ ] Amelia (iOS Engineer) executes all 62 stories → Build Phase
- [ ] Phase 3: Test Phase (lint, build, flow tests, NFR assessment, full suite)
- [ ] Phase 4: Ship Phase (App Store submission)

---

**Bob (Story Writer) — 2026-02-28**
