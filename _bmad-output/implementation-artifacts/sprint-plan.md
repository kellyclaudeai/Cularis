# Cularis — Sprint Plan

**Project:** Cularis — Professional Restaurant Knowledge Base for iOS  
**Total Stories:** 62  
**Total Sprints:** 5  
**Estimated Duration:** 15.5 days  
**Parallelization:** Up to 8 concurrent stories per sprint (when independent)

---

## Sprint Structure Overview

| Sprint | Focus | Stories | Duration | Max Concurrent |
|--------|-------|---------|----------|----------------|
| **Sprint 1** | Foundation & Setup | 8 | 2 days | 3 (after 1.1 completes) |
| **Sprint 2** | Core CRUD & UI | 16 | 3 days | 8 (parallel UI + features) |
| **Sprint 3** | Search, Filter, Source | 16 | 3 days | 8 (parallel epics) |
| **Sprint 4** | Export, Bulk Ops, Settings | 16 | 3 days | 8 (parallel features) |
| **Sprint 5** | Onboarding, Sync, Polish | 6 | 1.5 days | 6 (parallel polish) |

**Note:** Sprint durations assume full 8-hour working days with concurrent story execution where dependencies allow.

---

## Sprint 1: Foundation & Backend Setup
**Duration:** 2 days  
**Goal:** Establish project infrastructure, data models, authentication, and sync foundation

### Critical Path (Sequential)
These stories MUST complete in order before any others can start:

1. **Story 1.1** (2h) — Supabase Project Setup  
   - **Blocks:** ALL other stories (no backend = no implementation)
   - **Status:** CREATED
   - **Must complete first**

### Wave 1 (After 1.1) — 3 Concurrent Stories
Start immediately after Story 1.1 completes:

2. **Story 1.2** (1.5h) — SwiftData Restaurant Model  
   - **Dependencies:** None (can start after 1.1)
   - **Blocks:** 1.3, 1.7, all CRUD stories
   - **Status:** CREATED

3. **Story 1.4** (1h) — Supabase Client Configuration  
   - **Dependencies:** 1.1
   - **Blocks:** 1.5, 1.8, all sync stories
   - **Status:** CREATED

4. **Story 7.1** (1.5h) — Onboarding WHY Screen  
   - **Dependencies:** None (static UI, no services)
   - **Can run in parallel**
   - **Status:** CREATED

### Wave 2 (After Wave 1) — 4 Concurrent Stories

5. **Story 1.3** (1h) — SwiftData ModelContainer  
   - **Dependencies:** 1.2
   - **Blocks:** 1.7
   - **Status:** CREATED

6. **Story 1.5** (2h) — Authentication Service - Email  
   - **Dependencies:** 1.4
   - **Blocks:** 1.6, 1.8
   - **Status:** CREATED

7. **Story 7.2** (1.5h) — Onboarding HOW Screen  
   - **Dependencies:** 7.1
   - **Status:** CREATED

8. **Story 10.3** (1h) — Empty States - Zero Restaurants  
   - **Dependencies:** None (static UI)
   - **Can run in parallel**
   - **Status:** CREATED

### Wave 3 (After Wave 2) — 3 Concurrent Stories

9. **Story 1.6** (2h) — Authentication Service - Apple Sign In  
   - **Dependencies:** 1.5
   - **Status:** CREATED

10. **Story 1.7** (2h) — RestaurantStore Service - Local CRUD  
    - **Dependencies:** 1.2, 1.3
    - **Blocks:** ALL Epic 2 stories, 1.8
    - **Status:** CREATED

11. **Story 2.7** (2h) — Restaurant Detail View  
    - **Dependencies:** 1.2 (needs Restaurant model for read-only display)
    - **Can run in parallel with 1.6, 1.7**
    - **Status:** CREATED

### Wave 4 (Final Foundation)

12. **Story 1.8** (3h) — SyncService Foundation - Manual Sync  
    - **Dependencies:** 1.7, 1.5
    - **Completes Sprint 1**
    - **Status:** CREATED

**Sprint 1 Completion Criteria:**
- ✅ Supabase project live with schema + RLS
- ✅ SwiftData models + local CRUD working
- ✅ Auth (email + Apple) functional
- ✅ Manual sync working (SwiftData ↔ Supabase)

---

## Sprint 2: Core CRUD & UI
**Duration:** 3 days  
**Goal:** Build restaurant creation, editing, deletion, and home list UI

### Dependencies from Sprint 1
**Required completions:**
- ✅ Story 1.7 (RestaurantStore) — blocks ALL Epic 2 stories
- ✅ Story 1.2 (Restaurant model) — blocks UI components

### Parallel Execution — 8 Concurrent Stories

**Group A: Add Restaurant Form (Sequential Chain)**
1. **Story 2.1** (1h) — Add Restaurant Form - UI Shell  
   - **Dependencies:** None (can start immediately)
   - **Status:** CREATED

2. **Story 2.2** (2h) — Add Restaurant Form - Basic Info Fields  
   - **Dependencies:** 2.1
   - **Status:** CREATED

3. **Story 2.3** (1.5h) — Add Restaurant Form - Coverage & Source  
   - **Dependencies:** 2.2
   - **Status:** CREATED

4. **Story 2.4** (1.5h) — Add Restaurant Form - Notes & Tags  
   - **Dependencies:** 2.3
   - **Status:** CREATED

5. **Story 2.5** (1.5h) — Add Restaurant Form - Save Logic  
   - **Dependencies:** 2.4, 1.7
   - **Status:** CREATED

6. **Story 2.6** (1h) — Edit Restaurant Form  
   - **Dependencies:** 2.5
   - **Status:** CREATED

**Group B: Deletion & Home UI (Parallel to Form)**
7. **Story 2.8** (1.5h) — Restaurant Delete with Confirmation  
   - **Dependencies:** 2.7 (detail view), 1.7 (delete method)
   - **Can run in parallel to 2.1-2.6**
   - **Status:** CREATED

8. **Story 3.1** (1h) — Search Bar UI  
   - **Dependencies:** None (static UI component)
   - **Can run in parallel**
   - **Status:** CREATED

**Group C: Source Attribution (Parallel)**
9. **Story 4.1** (1h) — Source Type Picker  
   - **Dependencies:** 2.3 (refines that story)
   - **Can run in parallel to 2.4+**
   - **Status:** CREATED

10. **Story 4.2** (1h) — Source Detail Conditional Field  
    - **Dependencies:** 4.1
    - **Status:** CREATED

11. **Story 4.3** (1h) — Source Icon Display in List  
    - **Dependencies:** None (UI component)
    - **Status:** CREATED

**Group D: Settings Foundation (Parallel)**
12. **Story 8.1** (2h) — Settings Screen UI  
    - **Dependencies:** None (static UI)
    - **Can run in parallel**
    - **Status:** CREATED

13. **Story 8.2** (1h) — Sign Out Flow  
    - **Dependencies:** 8.1, 1.5
    - **Status:** CREATED

**Group E: Loading States (Parallel)**
14. **Story 10.1** (2h) — Loading States - Skeleton Screens  
    - **Dependencies:** None (UI components)
    - **Can run in parallel**
    - **Status:** CREATED

15. **Story 10.2** (2h) — Error Handling - Network & Auth  
    - **Dependencies:** None (generic error UI)
    - **Can run in parallel**
    - **Status:** CREATED

**Group F: Paywall Foundation (Parallel)**
16. **Story 7.3** (2h) — Paywall UI  
    - **Dependencies:** None (static UI)
    - **Can run in parallel**
    - **Status:** CREATED

**Sprint 2 Completion Criteria:**
- ✅ Full CRUD workflow (create, read, edit, delete restaurants)
- ✅ Home list with restaurant rows
- ✅ Source attribution system integrated
- ✅ Settings screen scaffolded
- ✅ Error handling and loading states in place

---

## Sprint 3: Search, Filtering & Advanced Features
**Duration:** 3 days  
**Goal:** Full-text search, multi-criteria filtering, paywall integration

### Dependencies from Sprint 2
**Required completions:**
- ✅ Story 2.5 (Save logic) — need restaurants to search
- ✅ Story 3.1 (Search bar UI) — need UI shell

### Parallel Execution — 8 Concurrent Stories

**Group A: Search & Filter (Sequential Chain)**
1. **Story 3.2** (2h) — Full-Text Search - Local SwiftData  
   - **Dependencies:** 3.1, 1.7
   - **Status:** CREATED

2. **Story 3.3** (1h) — Filter Button & Active Count Badge  
   - **Dependencies:** None (UI component)
   - **Can run in parallel to 3.2**
   - **Status:** CREATED

3. **Story 3.4** (2h) — Filter Sheet - Coverage Status  
   - **Dependencies:** 3.3
   - **Status:** CREATED

4. **Story 3.5** (2h) — Filter Sheet - All Filter Sections  
   - **Dependencies:** 3.4
   - **Status:** CREATED

5. **Story 3.6** (1.5h) — Apply Filters to Home List  
   - **Dependencies:** 3.5, 3.2
   - **Status:** CREATED

6. **Story 3.7** (1.5h) — Sort Options  
   - **Dependencies:** None (independent feature)
   - **Can run in parallel to 3.2-3.6**
   - **Status:** CREATED

7. **Story 3.8** (1h) — Empty States - No Results  
   - **Dependencies:** 3.6
   - **Status:** CREATED

**Group B: Source Filtering (Parallel)**
8. **Story 4.4** (1h) — Filter by Source Type  
   - **Dependencies:** 3.5, 4.1
   - **Status:** CREATED

**Group C: Paywall Integration (Parallel)**
9. **Story 7.4** (3h) — PaywallService - StoreKit 2  
   - **Dependencies:** None (service layer)
   - **Can run in parallel to search stories**
   - **Status:** CREATED

10. **Story 7.5** (2h) — Paywall Purchase Flow  
    - **Dependencies:** 7.3, 7.4
    - **Status:** CREATED

11. **Story 7.6** (1.5h) — Pro Gate Logic  
    - **Dependencies:** 7.4
    - **Status:** CREATED

**Group D: Settings Advanced (Parallel)**
12. **Story 8.3** (1h) — Subscription Management Links  
    - **Dependencies:** 8.1, 7.4
    - **Can run in parallel**
    - **Status:** CREATED

**Group E: Export Foundation (Parallel)**
13. **Story 5.1** (1.5h) — Export Sheet UI  
    - **Dependencies:** None (static UI)
    - **Can run in parallel**
    - **Status:** CREATED

14. **Story 5.2** (2h) — Markdown Export Generator  
    - **Dependencies:** None (service layer)
    - **Can run in parallel**
    - **Status:** CREATED

15. **Story 5.3** (2h) — CSV Export Generator  
    - **Dependencies:** None (service layer)
    - **Can run in parallel**
    - **Status:** CREATED

16. **Story 5.4** (3h) — PDF Export Generator  
    - **Dependencies:** None (service layer)
    - **Can run in parallel**
    - **Status:** CREATED

**Sprint 3 Completion Criteria:**
- ✅ Full-text search functional
- ✅ Multi-criteria filtering working (coverage, cuisine, city, source, tags)
- ✅ Sort options implemented
- ✅ PaywallService + StoreKit 2 integration complete
- ✅ Export generators implemented (Markdown, CSV, PDF)

---

## Sprint 4: Export, Bulk Operations & Advanced Settings
**Duration:** 3 days  
**Goal:** Complete export feature, bulk operations, settings integration

### Dependencies from Sprint 3
**Required completions:**
- ✅ Story 7.4 (PaywallService) — blocks export gate
- ✅ Story 5.2, 5.3, 5.4 (Export generators) — blocks export integration

### Parallel Execution — 8 Concurrent Stories

**Group A: Export Integration (Sequential Chain)**
1. **Story 5.5** (1.5h) — Export Share Sheet Integration  
   - **Dependencies:** 5.2, 5.3, 5.4
   - **Status:** CREATED

2. **Story 5.6** (1h) — Pro Gate on Export  
   - **Dependencies:** 5.1, 7.4
   - **Status:** CREATED

**Group B: Bulk Operations (Sequential Chain)**
3. **Story 6.1** (2h) — Multi-Select UI Mode  
   - **Dependencies:** None (UI layer)
   - **Can run in parallel to export**
   - **Status:** CREATED

4. **Story 6.2** (2h) — Batch Tag Application  
   - **Dependencies:** 6.1
   - **Status:** CREATED

5. **Story 6.3** (2h) — Batch Status Update  
   - **Dependencies:** 6.1
   - **Can run in parallel to 6.2**
   - **Status:** CREATED

6. **Story 6.4** (2h) — Batch Delete  
   - **Dependencies:** 6.1
   - **Can run in parallel to 6.2, 6.3**
   - **Status:** CREATED

7. **Story 6.5** (2h) — Error Handling for Partial Failures  
   - **Dependencies:** 6.2, 6.3, 6.4
   - **Status:** CREATED

8. **Story 6.6** (2h) — Progress Indicators  
   - **Dependencies:** 6.2, 6.3, 6.4
   - **Can run in parallel to 6.5**
   - **Status:** CREATED

**Group C: Settings Advanced (Parallel)**
9. **Story 8.4** (2h) — Export Defaults Configuration  
   - **Dependencies:** 8.1, 5.1
   - **Can run in parallel to bulk ops**
   - **Status:** CREATED

**Group D: Sync & Offline Foundation (Parallel)**
10. **Story 9.1** (1h) — SwiftData Local Cache Setup  
    - **Dependencies:** 1.2, 1.7 (already complete)
    - **Can run in parallel**
    - **Status:** CREATED

11. **Story 9.2** (2h) — Background Sync Every 30s  
    - **Dependencies:** 1.8
    - **Can run in parallel**
    - **Status:** CREATED

12. **Story 9.3** (3h) — Realtime Subscription Setup  
    - **Dependencies:** 1.8
    - **Can run in parallel to 9.2**
    - **Status:** CREATED

13. **Story 9.4** (1.5h) — Conflict Resolution  
    - **Dependencies:** 9.3
    - **Status:** CREATED

14. **Story 9.5** (2h) — Connection Error Handling  
    - **Dependencies:** 9.3
    - **Can run in parallel to 9.4**
    - **Status:** CREATED

15. **Story 9.6** (1.5h) — Offline Mode UI  
    - **Dependencies:** 9.5
    - **Status:** CREATED

**Sprint 4 Completion Criteria:**
- ✅ Export feature complete with Pro gate
- ✅ Bulk operations (tag, status, delete) working
- ✅ Progress indicators for bulk ops
- ✅ Background sync + Realtime subscription functional
- ✅ Offline mode with connection error handling

---

## Sprint 5: Polish & Performance
**Duration:** 1.5 days  
**Goal:** Performance testing, final polish, onboarding flow complete

### Dependencies from Sprint 4
**Required completions:**
- ✅ All core features functional
- ✅ Sync system working

### Parallel Execution — 6 Concurrent Stories

**Group A: Performance Testing (Sequential)**
1. **Story 10.4** (2h) — Performance Testing - 1,000+ Records  
   - **Dependencies:** All prior stories (full app required)
   - **Status:** CREATED
   - **Note:** This is final validation, can run as last story

**All other Sprint 5 stories already completed in earlier sprints:**
- Story 7.1 ✅ (Sprint 1)
- Story 7.2 ✅ (Sprint 1)
- Story 7.3 ✅ (Sprint 2)
- Story 10.1 ✅ (Sprint 2)
- Story 10.2 ✅ (Sprint 2)
- Story 10.3 ✅ (Sprint 1)

**Sprint 5 Focus:** Final integration testing, performance validation, bug fixes

**Sprint 5 Completion Criteria:**
- ✅ Performance targets met (60fps scrolling, <200ms search)
- ✅ All error handling validated
- ✅ Onboarding flow polished
- ✅ Ready for TestFlight beta

---

## Sprint Dependency Graph (High-Level)

```
Sprint 1 (Foundation)
    ↓
    ├─→ Sprint 2 (CRUD & UI)
    │       ↓
    │       ├─→ Sprint 3 (Search, Filter, Paywall)
    │       │       ↓
    │       │       └─→ Sprint 4 (Export, Bulk, Sync)
    │       │               ↓
    │       └───────────────┴─→ Sprint 5 (Polish & Performance)
```

**Critical Path:** 1.1 → 1.2 → 1.3 → 1.7 → 2.1-2.6 → 3.2 → 7.4 → 5.5 → 10.4

**Longest Sequential Chain:** 12 stories (Foundation → CRUD → Search → Paywall → Export → Testing)

**Parallelization Savings:**
- Without parallelization: ~62 stories × 1.5h avg = 93 hours (11.6 days)
- With parallelization: ~15.5 days (8h/day) = 124 hours effective
- Efficiency gain: ~33% faster with 8 concurrent developers

---

## Story Assignment Recommendations

**For optimal sprint velocity, assign stories to developers based on these specializations:**

### Developer 1: Foundation & Services
- Epic 1 (Foundation)
- Epic 9 (Sync & Offline)
- Story 7.4 (PaywallService)

### Developer 2: Core CRUD & Forms
- Epic 2 (Restaurant CRUD)
- Story 6.1-6.4 (Bulk Operations)

### Developer 3: Search & Filtering
- Epic 3 (Search & Filtering)
- Story 3.2, 3.6 (Search implementation)

### Developer 4: Export & PDF
- Epic 5 (Export)
- Story 5.4 (PDF generator — most complex)

### Developer 5: UI/UX Polish
- Epic 7 (Onboarding & Paywall UI)
- Epic 10 (Polish & Performance)
- Story 10.1, 10.2 (Loading states, error handling)

### Developer 6: Source Attribution & Settings
- Epic 4 (Source Attribution)
- Epic 8 (Settings & Account)

### Developer 7: Bulk Operations UI
- Epic 6 (Bulk Operations)
- Story 6.5, 6.6 (Error handling, progress indicators)

### Developer 8: Performance & Testing
- Story 10.4 (Performance testing)
- Integration testing support
- Bug fixes across all epics

---

## Sprint Milestones

### Sprint 1 Milestone: "Foundation Complete"
**Deliverable:** Working auth + local SwiftData + manual sync
**Demo:** User can sign in, create a restaurant locally, manually trigger sync to Supabase

### Sprint 2 Milestone: "Core CRUD Complete"
**Deliverable:** Full restaurant creation/editing/deletion workflow
**Demo:** User can add restaurant with all fields, edit, delete, view detail

### Sprint 3 Milestone: "Search & Paywall Complete"
**Deliverable:** Search, filtering, and StoreKit 2 subscription working
**Demo:** User can search, filter, and subscribe to Pro tier

### Sprint 4 Milestone: "Export & Bulk Ops Complete"
**Deliverable:** Export (Markdown/CSV/PDF) and bulk operations functional
**Demo:** User exports 100 restaurants to Markdown, batch tags 50 restaurants

### Sprint 5 Milestone: "Production Ready"
**Deliverable:** Performance validated, all polish complete
**Demo:** App handles 1,000+ restaurants with no lag, ready for TestFlight

---

## Risk Mitigation

### High-Risk Stories (Require Extra Attention)
- **Story 1.8** (SyncService) — Complex conflict resolution, allocate 4h not 3h
- **Story 5.4** (PDF Export) — Memory constraints with 1,000+ records, needs optimization
- **Story 6.5** (Partial Failure Handling) — Edge cases, requires thorough testing
- **Story 9.3** (Realtime Subscription) — Network edge cases, retry logic critical
- **Story 10.4** (Performance Testing) — May uncover issues requiring rework

### Blocked Story Escalation
If any story is blocked for >4 hours:
1. Developer posts in `#cularis-dev` channel
2. Project Lead re-assigns to unblock critical path
3. Blocked story moves to next sprint if non-critical

### Sprint Overflow Policy
If Sprint N exceeds estimated duration:
- **Critical stories:** Pull forward into Sprint N+1
- **Polish stories:** Defer to Sprint 5
- **Max sprint extension:** +0.5 days (no more than 3.5 days total)

---

## Success Criteria

### Sprint Velocity Target
- **Average story completion:** 1.5 hours per story
- **Daily throughput:** 32-40 story-hours (8 developers × 4-5h effective work)
- **Sprint 1-4:** Complete on schedule (no delays)
- **Sprint 5:** Buffer for bug fixes + performance optimization

### Definition of Done (Per Story)
- ✅ Acceptance criteria all passing
- ✅ Unit tests written (for service layer stories)
- ✅ UI tests written (for UI-heavy stories)
- ✅ SwiftLint passing (no warnings)
- ✅ Code reviewed by one other developer
- ✅ Merged to `main` branch

### Sprint Review Checklist (End of Each Sprint)
- [ ] All stories in "DONE" state
- [ ] Demo prepared for milestone
- [ ] No blocking bugs for next sprint
- [ ] Retrospective completed
- [ ] Next sprint stories ready to start

---

**Sprint Plan Complete — Ready for Implementation**

**Next Steps:**
1. Assign developers to specializations
2. Kick off Sprint 1 with Story 1.1
3. Daily standups to track velocity
4. Sprint reviews at end of each sprint
5. Final integration testing in Sprint 5
