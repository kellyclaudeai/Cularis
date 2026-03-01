# Cularis — Product Requirements Document

**Project ID:** restaurant-watchlist-2026-02-24-2332  
**Date:** 2026-02-28  
**Platform:** iOS  
**Domain:** cularis.com  
**Agent:** John (PM)

---

## 1. Product Vision

Cularis is a professional restaurant knowledge base for iOS — a dedicated research corpus for food writers, restaurant critics, culinary newsletter authors, and concierge staff who track hundreds of restaurants as a professional activity. Think Notion for restaurants, but purpose-built with domain-specific fields and professional export.

### Problem Statement

Food writers, restaurant critics, and culinary newsletter authors manage 200–1,000+ restaurant saves as part of their professional work — but have no dedicated tool for it. They cobble together Notion databases (requiring hours of manual setup), Airtable spreadsheets, or generic Apple Notes — none of which offer restaurant-specific fields (coverage status, source attribution, cuisine, editorial notes) or professional export formats (Markdown, CSV for newsletter drafts). 

Casual users face a parallel but lighter version: restaurant saves in Google Maps, Instagram, and Notes accumulate into unusable graveyards because no tool preserves *why* a restaurant was saved or surfaces it at the right moment.

### Target Users

**Primary:** Food writers, restaurant critics, culinary newsletter authors (Substack food beat), hotel concierge staff, and culinary travel influencers who track 200–1,000+ restaurants professionally. They already spend 3–5 hours setting up and maintaining custom Notion databases because no better tool exists. Tight, communicative community — IACP, food Twitter, Substack food vertical.

**Secondary:** Serious food-obsessed consumers who discover restaurants through TikTok, newsletters, and friends and want more than a cluttered Google Maps "Want to Go" list.

---

## 2. Core Features (MVP)

### 2.1 Restaurant Record Management
- Create, read, update, delete restaurant records
- **Professional fields:**
  - Name (required)
  - Cuisine type(s)
  - Neighborhood
  - City / location
  - Coverage status: `want-to-visit` | `visited` | `reviewed` | `published`
  - Source attribution (who recommended, which platform, which issue)
  - Editorial notes (rich text)
  - Date saved (auto-captured)
  - Tags (user-defined)
- Rich editing interface optimized for quick entry
- Validation: name + city minimum required

### 2.2 Search & Filtering
- Full-text search across restaurant name, cuisine, notes, tags
- Filter by:
  - Coverage status
  - Cuisine type
  - City
  - Neighborhood
  - Source attribution
  - Tags
- Sort by: date saved (newest/oldest), name (A-Z), coverage status
- Combined filters (AND logic)
- Search results update in real-time as user types

### 2.3 Source Attribution System
- Track where each restaurant recommendation came from:
  - Friend recommendation (name field)
  - Newsletter (publication + issue)
  - Instagram / TikTok (handle)
  - Press trip / event
  - Other (free text)
- Filter restaurants by source
- Export includes source attribution

### 2.4 Professional Export
Three export formats for professional workflows:

**Markdown Export:**
- Formatted list ready for newsletter draft
- Includes restaurant name, cuisine, status, notes
- Customizable: select which fields to include
- Copy to clipboard or share via iOS share sheet

**CSV Export:**
- All fields in spreadsheet format
- For use in Airtable, Excel, Google Sheets
- Full data portability

**PDF List View:**
- Clean, printable list
- Organized by coverage status or custom filter
- Professional formatting for offline reference

### 2.5 Bulk Operations
Designed for users managing 500+ records:
- Batch tag application (select multiple restaurants → apply tag)
- Batch status update (mark multiple as "visited", "published", etc.)
- Batch delete
- Performance: no UI lag with 1,000+ records
- Smooth scrolling, instant search results

### 2.6 Cloud Sync
- Supabase backend for data storage
- Real-time sync across iPhone ↔ iPad
- Conflict resolution: last-write-wins
- Offline mode: local cache, sync on reconnect
- Auth via Supabase (email + Apple Sign In)

---

## 3. Monetization

**Model:** Subscription  
**Gate:** Soft gate — free tier up to 50 restaurant records (full feature access, no export); Pro tier unlocked via paywall

**Tiers:**
- **Annual: $149/yr** (ASC Product ID: TBD) — hero tier, "Best Value" badge, $12.42/month equivalent
- **Monthly: $19.99/mo** (ASC Product ID: TBD)
- **Weekly: $7.99/wk** (ASC Product ID: TBD)

**Subscription Group:** cularis-subscriptions

**Free Tier Limits:**
- Up to 50 restaurant records
- All CRUD features enabled
- Full search & filtering
- No export (Markdown, CSV, PDF)
- No bulk operations

**Pro Tier Unlocks:**
- Unlimited restaurant records
- All export formats (Markdown, CSV, PDF)
- Bulk operations (batch tag, batch status)
- Priority support
- Early access to new features

**Gate Trigger:**
- Paywall appears when user attempts:
  - Creating 51st restaurant record
  - Using export feature (any format)
  - Using bulk operations
- Restore Purchases link on paywall
- "Upgrade to Pro" CTA visible in Settings at all times

**Pricing Rationale:**
Target market (professional food writers, critics, newsletter authors) has proven willingness to pay for professional tools. Positioning higher than consumer apps ($9.99/mo) aligns with B2B/prosumer value. Revenue target: 200 paying professionals × $149/yr = $29,800 ARR Year 1 (conservative).

**Product ID Convention:**
- `com.kellyclaudeai.cularis.weekly`
- `com.kellyclaudeai.cularis.monthly`
- `com.kellyclaudeai.cularis.annual`

---

## 4. Onboarding Flow

**Flow:** Benefits-oriented + function-oriented, 3 screens (horizontal swipe pagination with page dots)

### Screen 1: WHY — Value Proposition
- **Headline:** "Your Professional Restaurant Research Corpus"
- **Illustration:** App icon or stylized notebook with restaurant cards
- **Bullets:**
  - Track 200+ restaurants with professional fields
  - Never lose where you heard about a spot
  - Export ready-to-publish lists in seconds
- **CTA:** "Get Started" → advances to Screen 2

### Screen 2: HOW — Action Model (1-2-3)
- **Headline:** "Here's How It Works"
- **Steps:**
  1. **Save** — Add restaurants with cuisine, status, source
  2. **Filter** — Find by coverage status, cuisine, or source
  3. **Export** — Markdown, CSV, or PDF for your workflow
- **CTA:** "Continue" → advances to Screen 3 (Paywall)

### Screen 3: Paywall
- See § 3 Monetization for full paywall spec
- Annual tier pre-selected with "Best Value" badge
- "Start Free Trial" CTA (takes user to free tier, no payment required)
- "Restore Purchases" link in footer

**Auth Gate Timing:** After onboarding, user can start using the app immediately with free tier (50 records). No forced auth before value demonstration. Optional: "Sign in to sync across devices" prompt appears after user creates their first restaurant record.

**Skip Button:** Top-right "Skip" on screens 1–2 (jumps to paywall screen). User cannot skip paywall screen — must make a choice (subscribe or use free tier).

---

## 5. Technical Architecture

### 5.1 Platform & Stack
- **Platform:** iOS 18.0+ (iPhone primary, iPad optimized)
- **Language:** Swift 6.0
- **Framework:** SwiftUI + MVVM architecture (`@Observable` ViewModels)
- **Package Manager:** SPM (Swift Package Manager)
- **Project Generator:** XcodeGen (`project.yml` source of truth)

### 5.2 Backend & Services
- **Backend:** Supabase
  - **Database:** Postgres with full-text search
  - **Auth:** Supabase Auth (email + Apple Sign In)
  - **Storage:** Supabase Storage (for export file caching if needed)
- **Analytics:** Firebase Analytics (opt-in)
- **Payments:** StoreKit 2 (native Apple IAP)
- **Optional:** Google Places API for restaurant autocomplete/geocoding (moderate cost, deferred to post-MVP if budget allows)

### 5.3 Data Model

**Restaurant Record (Supabase `restaurants` table):**
```sql
restaurants:
  id: uuid (PK)
  user_id: uuid (FK → auth.users)
  name: text (required)
  cuisine_types: text[] (array)
  neighborhood: text
  city: text (required)
  coverage_status: enum (want-to-visit | visited | reviewed | published)
  source_type: enum (friend | newsletter | instagram | tiktok | press-trip | other)
  source_detail: text (friend name, newsletter name, handle, etc.)
  editorial_notes: text (rich text / markdown)
  tags: text[] (user-defined tags)
  date_saved: timestamptz (auto, indexed)
  created_at: timestamptz
  updated_at: timestamptz
```

**Indexes:**
- `user_id` (for user-scoped queries)
- `date_saved DESC` (default sort)
- `coverage_status` (for filtering)
- Full-text search index on `name`, `editorial_notes`, `tags`

**Row-Level Security (RLS):**
- Users can only read/write their own restaurant records
- Policy: `user_id = auth.uid()`

### 5.4 Local Data (SwiftData)
- **Local cache** for offline mode (SwiftData `@Model`)
- Sync strategy: fetch all user records on launch, local-first CRUD
- Background sync task: push local changes to Supabase every 30 seconds (if online)
- Conflict resolution: last-write-wins (server timestamp authoritative)

### 5.5 Export Implementation
- **Markdown:** Template-based string builder, copy to clipboard or share sheet
- **CSV:** Generate CSV string from filtered records, share via share sheet
- **PDF:** Use `PDFKit` to render restaurant list, share via share sheet
- All exports respect current filter/sort state

---

## 6. User Experience Requirements

### 6.1 Core Screens

**Home Screen (Restaurant List):**
- Default view: all restaurants, sorted by date saved (newest first)
- Search bar at top (full-text search)
- Filter button (opens filter sheet)
- Sort button (dropdown: date saved, name, status)
- FAB (floating action button): "+" to add new restaurant
- Each list item shows: name, cuisine, neighborhood, status badge, source icon
- Swipe actions: Edit | Delete
- Tap row → Detail View
- Empty state: "No restaurants yet. Tap + to add your first spot."

**Add/Edit Restaurant Screen:**
- Form with all professional fields
- Required: name, city
- Coverage status: segmented control (4 options)
- Source attribution: picker for type + text field for detail
- Tags: multi-select or text input with comma separation
- Cuisine types: multi-select picker (common cuisines + "Other")
- Editorial notes: multi-line text editor
- Save button (top-right)
- Cancel button (top-left)

**Detail View:**
- Read-only display of all fields
- Edit button (top-right)
- Share button (export this record as Markdown snippet)
- Delete button (bottom, destructive style)

**Filter Sheet:**
- Coverage status (checkboxes: all, want-to-visit, visited, reviewed, published)
- Cuisine type (multi-select)
- City (multi-select from user's saved cities)
- Source type (multi-select)
- Tags (multi-select from user's tags)
- "Apply" button
- "Clear All" button
- Active filter count badge on Filter button in Home Screen

**Export Sheet:**
- Format picker: Markdown | CSV | PDF
- "Include fields" options (checkboxes for each field)
- Preview button (shows rendered export)
- "Share" button (iOS share sheet)
- Export respects current filter state
- Pro gate: if free tier user, show "Upgrade to Pro" CTA

**Settings Screen:**
- Account section: email, "Sign Out" button
- Subscription section: current tier, "Manage Subscription" (opens App Store subscriptions), "Restore Purchases"
- Export defaults: toggle which fields to include by default
- About: version number, Privacy Policy link, Terms link, "Contact Support"

### 6.2 Navigation
- `NavigationStack` with tab bar (if multi-tab) or single-stack (if single-flow)
- Suggested tabs:
  - **Restaurants** (home list)
  - **Search** (dedicated search/filter UI)
  - **Settings**
- Or: single-tab with search/filter built into home screen (simpler for MVP)

### 6.3 Performance Requirements
- List scrolling: 60fps with 1,000+ records
- Search results: < 200ms response time
- Sync: background, non-blocking (user can continue working)
- Export generation: < 2 seconds for 500 records

---

## 7. Stories Breakdown (Estimated)

**Epic 1: Foundation (8 stories)**
- Supabase project setup, schema, RLS policies
- SwiftData models + local store
- Authentication (Apple Sign In + email/password)
- Sync service (Supabase ↔ local SwiftData)

**Epic 2: Restaurant CRUD (8 stories)**
- Add restaurant form (all professional fields)
- Edit restaurant form
- Delete restaurant (with confirmation)
- Detail view (read-only display)
- Home list view (scrolling, empty state)
- Swipe actions (edit, delete)
- Validation (name + city required)
- Cuisine picker UI

**Epic 3: Search & Filtering (8 stories)**
- Full-text search implementation (Supabase query)
- Filter sheet UI (coverage status, cuisine, city, source, tags)
- Apply filters to list
- Sort options (date, name, status)
- Real-time search (debounced)
- Active filter badge
- Clear filters
- Performance optimization (1,000+ records)

**Epic 4: Source Attribution (4 stories)**
- Source type picker (friend, newsletter, etc.)
- Source detail text field
- Filter by source
- Display source icon in list

**Epic 5: Export (6 stories)**
- Markdown export (template + share sheet)
- CSV export (generator + share sheet)
- PDF export (PDFKit rendering + share sheet)
- Export sheet UI (format picker, field selection)
- Export preview
- Pro gate on export

**Epic 6: Bulk Operations (4 stories)**
- Multi-select mode in list
- Batch tag application
- Batch status update
- Batch delete (with confirmation)

**Epic 7: Onboarding & Paywall (6 stories)**
- Onboarding WHY screen (value prop)
- Onboarding HOW screen (1-2-3 action model)
- Paywall screen (3 tiers, Annual hero, restore purchases)
- SubscriptionService protocol + StoreKit 2 implementation
- Pro gate logic (record count, export, bulk ops)
- Paywall bypass (DEBUG only, `#if DEBUG`, test flag)

**Epic 8: Settings & Account (4 stories)**
- Settings screen UI
- Subscription management (tier display, manage subscription link)
- Account management (sign out)
- About section (version, links)

**Epic 9: Sync & Offline (4 stories)**
- Background sync task
- Offline mode (local cache)
- Conflict resolution (last-write-wins)
- Sync status indicator

**Epic 10: Polish & Performance (4 stories)**
- Loading states (skeleton screens)
- Error handling (network errors, auth errors)
- Empty states (no results, no restaurants)
- Performance testing (1,000+ records)

**Total Estimated Stories:** 56 stories (42–52 range from intake, adjusted for full feature set)

---

## 8. Success Metrics

### Phase 1 (MVP Launch — Month 1)
- 50 beta users (food writer community outreach)
- 70% activation rate (onboarding → first restaurant saved)
- 10 paying subscribers ($149/yr or $19.99/mo)

### Phase 2 (Growth — Month 3)
- 200 active users
- 40 paying subscribers (20% conversion rate)
- Average 150 restaurants per professional user
- 50% of paying users use export feature weekly

### Phase 3 (Scale — Month 6)
- 500 active users
- 100 paying subscribers
- $14,900 ARR
- NPS > 40 (professional user segment)

---

## 9. Out of Scope (Post-MVP)

**Deferred to v1.1+:**
- Google Places API integration (autocomplete for restaurant names)
- Photo uploads (restaurant photos)
- Shared lists (collaborate with other users)
- Desktop web app (export/edit from browser)
- Public restaurant profiles (discover restaurants saved by community)
- Advanced analytics (restaurant coverage trends over time)
- Map view (see saved restaurants on a map)
- Integration with reservation platforms (OpenTable, Resy)
- Import from Google Maps / Instagram saves

**Why deferred:**
- MVP proves core value (professional research corpus + export)
- Post-MVP features require additional infrastructure (image storage, collaboration logic)
- Professional users prioritize export + organization over discovery features

---

## 10. Competitive Landscape

**Direct Competitors:**
- **Truffle** ("Letterboxd for restaurants") — 318 App Store ratings after 4 years. Well-rated but failed to scale because casual users won't pay and they lacked professional features (no export, no source attribution, no coverage status workflow).

**Adjacent Tools:**
- **Notion** — professionals currently use Notion databases, but setup takes 3–5 hours and lacks restaurant-specific UX
- **Airtable** — similar to Notion, requires manual setup
- **Google Maps** — free, but "Want to Go" list is unstructured and doesn't track source or status
- **Apple Notes** — generic text notes, no structured fields

**Cularis Differentiation:**
- Purpose-built for professional food writers (not casual diners)
- Restaurant-specific fields (coverage status, source attribution)
- Professional export formats (Markdown for newsletters, CSV for spreadsheets)
- Designed for 200–1,000+ records (bulk operations, fast search)
- Professional pricing ($149/yr) filters for serious users with WTP

---

## 11. Risk & Mitigation

| Risk | Impact | Mitigation |
|------|--------|-----------|
| **iOS-only limits desktop workflow** | Medium | CSV/Markdown export creates bridge to desktop; iPad app addresses large-screen use case |
| **Professional market is small (~5,000 US food writers)** | Medium | Small TAM is also tight community — Product Hunt + 5 credible endorsements reaches most TAM |
| **Free tier cannibalization (50 records may be enough)** | Medium | 50-record limit intentionally low for professionals (who track 200–1,000+); free tier serves as extended trial |
| **Truffle precedent (4 years, no scale)** | Low | Truffle targeted casual users; Cularis targets professionals with proven WTP and business need |
| **Backend costs (Supabase)** | Low | Free tier supports 500+ users; Pro tier self-funds at 20 paying subscribers |

---

## 12. Launch Readiness Checklist

**Pre-Launch (Ship Phase):**
- [ ] App Store Connect app record created
- [ ] Subscription group + products created in ASC
- [ ] Product IDs written to `Config.swift`
- [ ] Privacy Policy + Terms of Use published (cularis.com/privacy, cularis.com/terms)
- [ ] TestFlight beta build uploaded
- [ ] 10 beta testers recruited (food writer community)
- [ ] Beta feedback collected + critical bugs fixed
- [ ] App Store screenshots + metadata prepared
- [ ] App Store review submission

**Post-Launch (Month 1):**
- [ ] Product Hunt launch (coordinated with operator)
- [ ] Food writer community outreach (IACP, Substack food vertical)
- [ ] 5 credible endorsements (food writers with active Twitter/Substack following)
- [ ] Monitor crash reports (Xcode Organizer)
- [ ] Monitor support requests (email)
- [ ] Weekly cohort analysis (activation, conversion, retention)

---

## 13. Appendix: Story Format Rules

All stories written by Bob (Story Writer) must follow this format:

**Story Title:** `Story {N}.{M}: {Title}`
- Never US-1, FOUND-001, AGENT-001, or any other format
- Example: `Story 2.3: Add Restaurant Form UI`

**Story Structure:**
- **Description:** What this story delivers (1-2 sentences)
- **Acceptance Criteria:** Testable checkboxes (each criterion = one test case)
- **Estimated Effort:** 1–3 hours max (vertical slices, small scope)
- **Dependencies:** List prerequisite stories (if any)

**Example:**

```markdown
## Story 2.3: Add Restaurant Form UI

### Description
Implement the Add Restaurant form with all professional fields (name, cuisine, neighborhood, city, coverage status, source attribution, editorial notes, tags).

### Acceptance Criteria
- [ ] Form includes text fields for name, neighborhood, city
- [ ] Form includes multi-select picker for cuisine types
- [ ] Form includes segmented control for coverage status (4 options)
- [ ] Form includes source attribution picker (type) + text field (detail)
- [ ] Form includes multi-line text editor for editorial notes
- [ ] Form includes tags input (comma-separated or multi-select)
- [ ] Save button validates required fields (name + city)
- [ ] Cancel button dismisses form without saving
- [ ] Form is keyboard-aware (scrolls to keep active field visible)

### Estimated Effort
2 hours

### Dependencies
- Story 2.1: SwiftData Restaurant model
- Story 1.4: Local restaurant store service
```

---

**End of PRD**

**Next Steps:**
1. Project Lead (PL) spawns Winston to create `architecture.md`
2. PL spawns Sally to create `ux-design.md`
3. PL spawns Bob to create `epics.md` (with detailed stories following format above)
4. PL orchestrates Phase 3 (Test Phase) after all Build Phase stories complete
