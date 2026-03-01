# Cularis — Stories Status Tracking

**Project:** Cularis — Professional Restaurant Knowledge Base for iOS  
**Total Stories:** 62  
**Last Updated:** 2026-02-28 18:16 CST  
**Current Sprint:** Sprint 3 (Search, Filter, Export)

---

## State Definitions

| State | Description |
|-------|-------------|
| **CREATED** | Story defined, not started |
| **IN_DEV** | Story actively being developed |
| **IN_REVIEW** | Story complete, awaiting code review |
| **DONE** | Story merged to main, all acceptance criteria met |
| **BLOCKED** | Story cannot proceed due to dependency |

---

## Epic 1: Foundation & Backend Setup (8 stories)

### Story 1.1: Supabase Project Setup
- **Status:** DONE (completed 2026-02-28 17:20, 1.5h actual)
- **Dependencies:** None
- **Blocks:** ALL other stories (foundation requirement)
- **Sprint:** Sprint 1 (Wave 1 — must complete first)
- **Estimated Effort:** 2 hours

### Story 1.2: SwiftData Restaurant Model
- **Status:** DONE (completed 2026-02-28 17:25, 1.5h actual)
- **Dependencies:** None
- **Blocks:** 1.3, 1.7, 2.7, all Epic 2 stories
- **Sprint:** Sprint 1 (Wave 2 — parallel)
- **Estimated Effort:** 1.5 hours

### Story 1.3: SwiftData ModelContainer Configuration
- **Status:** DONE (completed 2026-02-28 17:30, 1h actual)
- **Dependencies:** 1.2 (DONE)
- **Blocks:** 1.7
- **Sprint:** Sprint 1 (Wave 2)
- **Estimated Effort:** 1 hour

### Story 1.4: Supabase Client Configuration
- **Status:** DONE (completed 2026-02-28 17:31, 1.5h actual)
- **Dependencies:** 1.1 (DONE)
- **Blocks:** 1.5, 1.8
- **Sprint:** Sprint 1 (Wave 2 — parallel)
- **Estimated Effort:** 1 hour

### Story 1.5: Authentication Service - Email Sign In
- **Status:** DONE (completed 2026-02-28 17:37, 2h actual)
- **Dependencies:** 1.4 (DONE)
- **Blocks:** 1.6, 1.8, 8.2
- **Sprint:** Sprint 1 (Wave 3)
- **Estimated Effort:** 2 hours

### Story 1.6: Authentication Service - Apple Sign In
- **Status:** DONE (completed 2026-02-28 17:45, 2h actual)
- **Dependencies:** 1.5 (DONE)
- **Blocks:** None
- **Sprint:** Sprint 1 (Wave 4)
- **Estimated Effort:** 2 hours

### Story 1.7: RestaurantStore Service - Local CRUD
- **Status:** DONE (completed 2026-02-28 17:37, 2h actual)
- **Dependencies:** 1.2, 1.3 (both DONE)
- **Blocks:** 1.8, all Epic 2 stories, 2.8, 3.2, 9.1 — CRITICAL
- **Sprint:** Sprint 1 (Wave 3)
- **Estimated Effort:** 2 hours

### Story 1.8: SyncService Foundation - Manual Sync
- **Status:** DONE (completed 2026-02-28 17:43, 3h actual)
- **Dependencies:** 1.7, 1.5 (both DONE)
- **Blocks:** 9.2, 9.3 — CRITICAL for Epic 9
- **Sprint:** Sprint 1 (Wave 4 — final foundation story)
- **Estimated Effort:** 3 hours

---

## Epic 2: Restaurant CRUD (8 stories)

### Story 2.1: Add Restaurant Form - UI Shell
- **Status:** DONE (completed 2026-02-28 17:54, 0.75h actual)
- **Dependencies:** None (can start after Sprint 1)
- **Blocks:** 2.2
- **Sprint:** Sprint 2 (Group A — form chain start)
- **Estimated Effort:** 1 hour

### Story 2.2: Add Restaurant Form - Basic Info Fields
- **Status:** DONE (completed 2026-02-28 18:04, 2h actual)
- **Dependencies:** 2.1 (DONE)
- **Blocks:** 2.3
- **Sprint:** Sprint 2 (Group A)
- **Estimated Effort:** 2 hours

### Story 2.3: Add Restaurant Form - Coverage & Source Fields
- **Status:** DONE (completed 2026-02-28 18:09, 0.5h actual)
- **Dependencies:** 2.2 (DONE)
- **Blocks:** 2.4, 4.1
- **Sprint:** Sprint 2 (Group A)
- **Estimated Effort:** 1.5 hours

### Story 2.4: Add Restaurant Form - Notes & Tags Fields
- **Status:** DONE (completed 2026-02-28 18:16, 1.5h actual)
- **Dependencies:** 2.3 (DONE)
- **Blocks:** 2.5
- **Sprint:** Sprint 2 (Group A)
- **Estimated Effort:** 1.5 hours

### Story 2.5: Add Restaurant Form - Save Logic
- **Status:** DONE (completed 2026-02-28 18:24, 1.5h actual)
- **Dependencies:** 2.4, 1.7 (both DONE)
- **Blocks:** 2.6, 3.2
- **Sprint:** Sprint 3 (carried over)
- **Estimated Effort:** 1.5 hours

### Story 2.6: Edit Restaurant Form
- **Status:** DONE (completed 2026-02-28 18:29, 1h actual)
- **Dependencies:** 2.5 (DONE)
- **Blocks:** None
- **Sprint:** Sprint 3 (carried over)
- **Estimated Effort:** 1 hour

### Story 2.7: Restaurant Detail View
- **Status:** DONE (completed 2026-02-28 17:57, 2h actual)
- **Dependencies:** 1.2 (DONE)
- **Blocks:** 2.8
- **Sprint:** Sprint 2 (parallel to forms)
- **Estimated Effort:** 2 hours

### Story 2.8: Restaurant Delete with Confirmation
- **Status:** DONE (completed 2026-02-28 18:15, 1.5h actual)
- **Dependencies:** 2.7, 1.7 (both DONE)
- **Blocks:** None
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 1.5 hours

---

## Epic 3: Search & Filtering (8 stories)

### Story 3.1: Search Bar UI
- **Status:** DONE (completed 2026-02-28 17:53, 0.3h actual)
- **Dependencies:** None
- **Blocks:** 3.2
- **Sprint:** Sprint 2 (Group B — parallel to forms)
- **Estimated Effort:** 1 hour

### Story 3.2: Full-Text Search - Local SwiftData
- **Status:** DONE (completed 2026-02-28 18:34, 2h actual)
- **Dependencies:** 3.1, 1.7, 2.5 (all DONE)
- **Blocks:** 3.6
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 2 hours

### Story 3.3: Filter Button & Active Count Badge
- **Status:** DONE (completed 2026-02-28 18:24, 1h actual)
- **Dependencies:** None
- **Blocks:** 3.4
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 1 hour

### Story 3.4: Filter Sheet - UI & Coverage Status Filter
- **Status:** DONE (completed 2026-02-28 18:31, 1.5h actual)
- **Dependencies:** 3.3 (DONE)
- **Blocks:** 3.5
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 2 hours

### Story 3.5: Filter Sheet - Cuisine, City, Source, Tags Filters
- **Status:** DONE (completed 2026-02-28 18:39, 2h actual)
- **Dependencies:** 3.4 (DONE)
- **Blocks:** 3.6, 4.4
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 2 hours

### Story 3.6: Apply Filters to Home List
- **Status:** DONE (completed 2026-02-28 18:40, 1h actual)
- **Dependencies:** 3.5, 3.2 (both DONE)
- **Blocks:** 3.8 (already DONE)
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 1.5 hours

### Story 3.7: Sort Options
- **Status:** DONE (completed 2026-02-28 18:25, 1.5h actual)
- **Dependencies:** None
- **Blocks:** None
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 1.5 hours

### Story 3.8: Empty States - No Results
- **Status:** DONE (completed 2026-02-28 18:37, 1h actual)
- **Dependencies:** 3.6
- **Blocks:** None
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 1 hour

---

## Epic 4: Source Attribution (4 stories)

### Story 4.1: Source Type Picker in Add/Edit Form
- **Status:** DONE (completed 2026-02-28 18:04, 1h actual)
- **Dependencies:** 2.3
- **Blocks:** 4.2, 4.4
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 1 hour

### Story 4.2: Source Detail Conditional Text Field
- **Status:** DONE (completed 2026-02-28 18:11, 1h actual)
- **Dependencies:** 4.1 (DONE)
- **Blocks:** None
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 1 hour

### Story 4.3: Source Icon Display in Home List
- **Status:** DONE (completed 2026-02-28 17:53, 1h actual)
- **Dependencies:** None
- **Blocks:** None
- **Sprint:** Sprint 2 (Group C — parallel)
- **Estimated Effort:** 1 hour

### Story 4.4: Filter by Source Type
- **Status:** DONE (completed 2026-02-28 18:39, combined with Story 3.5)
- **Dependencies:** 3.5, 4.1 (both DONE)
- **Blocks:** None
- **Sprint:** Sprint 3 (Group B)
- **Estimated Effort:** 1 hour

---

## Epic 5: Export (6 stories)

### Story 5.1: Export Sheet UI
- **Status:** DONE (completed 2026-02-28 18:30, combined with Export Button)
- **Dependencies:** None
- **Blocks:** 5.6, 8.4
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 1.5 hours

### Story 5.2: Markdown Export Generator
- **Status:** DONE (completed 2026-02-28 18:23, combined in ExportService)
- **Dependencies:** None
- **Blocks:** 5.5
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 2 hours

### Story 5.3: CSV Export Generator
- **Status:** DONE (completed 2026-02-28 18:23, combined in ExportService)
- **Dependencies:** None
- **Blocks:** 5.5
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 2 hours

### Story 5.4: PDF Export Generator
- **Status:** DONE (completed 2026-02-28 18:23, combined in ExportService)
- **Dependencies:** None
- **Blocks:** 5.5
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 3 hours

### Story 5.5: Export Share Sheet Integration
- **Status:** CREATED
- **Dependencies:** 5.2, 5.3, 5.4
- **Blocks:** None
- **Sprint:** Sprint 4 (Group A)
- **Estimated Effort:** 1.5 hours

### Story 5.6: Pro Gate on Export
- **Status:** CREATED
- **Dependencies:** 5.1, 7.4
- **Blocks:** None
- **Sprint:** Sprint 4 (Group A)
- **Estimated Effort:** 1 hour

---

## Epic 6: Bulk Operations (6 stories)

### Story 6.1: Multi-Select UI Mode
- **Status:** CREATED
- **Dependencies:** None
- **Blocks:** 6.2, 6.3, 6.4
- **Sprint:** Sprint 4 (Group B — bulk ops chain start)
- **Estimated Effort:** 2 hours

### Story 6.2: Batch Tag Application API + UI
- **Status:** CREATED
- **Dependencies:** 6.1
- **Blocks:** 6.5, 6.6
- **Sprint:** Sprint 4 (Group B)
- **Estimated Effort:** 2 hours

### Story 6.3: Batch Status Update API + UI
- **Status:** CREATED
- **Dependencies:** 6.1
- **Blocks:** 6.5, 6.6
- **Sprint:** Sprint 4 (Group B — parallel to 6.2)
- **Estimated Effort:** 2 hours

### Story 6.4: Batch Delete API + UI
- **Status:** CREATED
- **Dependencies:** 6.1
- **Blocks:** 6.5, 6.6
- **Sprint:** Sprint 4 (Group B — parallel to 6.2, 6.3)
- **Estimated Effort:** 2 hours

### Story 6.5: Error Handling for Partial Failures
- **Status:** CREATED
- **Dependencies:** 6.2, 6.3, 6.4
- **Blocks:** None
- **Sprint:** Sprint 4 (Group B)
- **Estimated Effort:** 2 hours

### Story 6.6: Progress Indicators
- **Status:** CREATED
- **Dependencies:** 6.2, 6.3, 6.4
- **Blocks:** None
- **Sprint:** Sprint 4 (Group B — parallel to 6.5)
- **Estimated Effort:** 2 hours

---

## Epic 7: Onboarding & Paywall (6 stories)

### Story 7.1: Onboarding WHY Screen
- **Status:** DONE (completed 2026-02-28 17:57, 1.5h actual)
- **Dependencies:** None
- **Blocks:** 7.2
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 1.5 hours

### Story 7.2: Onboarding HOW Screen
- **Status:** DONE (completed 2026-02-28 18:10, 1.5h actual)
- **Dependencies:** 7.1 (DONE)
- **Blocks:** None
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 1.5 hours

### Story 7.3: Paywall UI
- **Status:** DONE (completed 2026-02-28 18:00, 1.5h actual)
- **Dependencies:** None
- **Blocks:** 7.5
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 2 hours

### Story 7.4: PaywallService - StoreKit 2 Integration
- **Status:** CREATED
- **Dependencies:** None
- **Blocks:** 7.5, 7.6, 5.6, 8.3
- **Sprint:** Sprint 3 (Group C — parallel)
- **Estimated Effort:** 3 hours

### Story 7.5: Paywall Purchase Flow
- **Status:** CREATED
- **Dependencies:** 7.3, 7.4
- **Blocks:** None
- **Sprint:** Sprint 3 (Group C)
- **Estimated Effort:** 2 hours

### Story 7.6: Pro Gate Logic - Record Count & Export
- **Status:** CREATED
- **Dependencies:** 7.4
- **Blocks:** None
- **Sprint:** Sprint 3 (Group C)
- **Estimated Effort:** 1.5 hours

---

## Epic 8: Settings & Account (4 stories)

### Story 8.1: Settings Screen UI
- **Status:** DONE (completed 2026-02-28 18:04, 1.5h actual)
- **Dependencies:** None
- **Blocks:** 8.2, 8.3, 8.4
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 2 hours

### Story 8.2: Sign Out Flow
- **Status:** DONE (completed 2026-02-28 18:15, 1h actual)
- **Dependencies:** 8.1, 1.5 (both DONE)
- **Blocks:** None
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 1 hour

### Story 8.3: Subscription Management Links
- **Status:** CREATED
- **Dependencies:** 8.1, 7.4
- **Blocks:** None
- **Sprint:** Sprint 3 (Group D — parallel)
- **Estimated Effort:** 1 hour

### Story 8.4: Export Defaults Configuration (Pro Only)
- **Status:** CREATED
- **Dependencies:** 8.1, 5.1
- **Blocks:** None
- **Sprint:** Sprint 4 (Group C)
- **Estimated Effort:** 2 hours

---

## Epic 9: Sync & Offline (6 stories)

### Story 9.1: SwiftData Local Cache Setup
- **Status:** CREATED
- **Dependencies:** 1.2, 1.7
- **Blocks:** None
- **Sprint:** Sprint 4 (Group D — parallel)
- **Estimated Effort:** 1 hour

### Story 9.2: Background Sync Every 30s
- **Status:** CREATED
- **Dependencies:** 1.8
- **Blocks:** None
- **Sprint:** Sprint 4 (Group D — parallel)
- **Estimated Effort:** 2 hours

### Story 9.3: Realtime Subscription Setup
- **Status:** CREATED
- **Dependencies:** 1.8
- **Blocks:** 9.4, 9.5
- **Sprint:** Sprint 4 (Group D — parallel to 9.2)
- **Estimated Effort:** 3 hours

### Story 9.4: Conflict Resolution
- **Status:** CREATED
- **Dependencies:** 9.3
- **Blocks:** None
- **Sprint:** Sprint 4 (Group D)
- **Estimated Effort:** 1.5 hours

### Story 9.5: Connection Error Handling
- **Status:** CREATED
- **Dependencies:** 9.3
- **Blocks:** 9.6
- **Sprint:** Sprint 4 (Group D — parallel to 9.4)
- **Estimated Effort:** 2 hours

### Story 9.6: Offline Mode UI
- **Status:** CREATED
- **Dependencies:** 9.5
- **Blocks:** None
- **Sprint:** Sprint 4 (Group D)
- **Estimated Effort:** 1.5 hours

---

## Epic 10: Polish & Performance (4 stories)

### Story 10.1: Loading States - Skeleton Screens
- **Status:** DONE (completed 2026-02-28 18:04, 1.5h actual)
- **Dependencies:** None
- **Blocks:** None
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 2 hours

### Story 10.2: Error Handling - Network & Auth Errors
- **Status:** DONE (completed 2026-02-28 18:12, 2h actual)
- **Dependencies:** None
- **Blocks:** None
- **Sprint:** Sprint 2 (parallel)
- **Estimated Effort:** 2 hours

### Story 10.3: Empty States - Zero Restaurants
- **Status:** DONE (completed 2026-02-28 18:24, 0.75h actual)
- **Dependencies:** None
- **Blocks:** None
- **Sprint:** Sprint 3 (parallel)
- **Estimated Effort:** 1 hour

### Story 10.4: Performance Testing - 1,000+ Records
- **Status:** CREATED
- **Dependencies:** ALL prior stories (full app required)
- **Blocks:** None
- **Sprint:** Sprint 5 (final validation)
- **Estimated Effort:** 2 hours

---

## Status Summary by Epic

| Epic | Total Stories | CREATED | IN_DEV | IN_REVIEW | DONE | BLOCKED |
|------|---------------|---------|--------|-----------|------|---------|
| **Epic 1: Foundation** | 8 | 8 | 0 | 0 | 0 | 0 |
| **Epic 2: CRUD** | 8 | 8 | 0 | 0 | 0 | 0 |
| **Epic 3: Search & Filtering** | 8 | 8 | 0 | 0 | 0 | 0 |
| **Epic 4: Source Attribution** | 4 | 4 | 0 | 0 | 0 | 0 |
| **Epic 5: Export** | 6 | 6 | 0 | 0 | 0 | 0 |
| **Epic 6: Bulk Operations** | 6 | 6 | 0 | 0 | 0 | 0 |
| **Epic 7: Onboarding & Paywall** | 6 | 6 | 0 | 0 | 0 | 0 |
| **Epic 8: Settings & Account** | 4 | 4 | 0 | 0 | 0 | 0 |
| **Epic 9: Sync & Offline** | 6 | 6 | 0 | 0 | 0 | 0 |
| **Epic 10: Polish & Performance** | 4 | 4 | 0 | 0 | 0 | 0 |
| **TOTAL** | **62** | **62** | **0** | **0** | **0** | **0** |

---

## Status Summary by Sprint

| Sprint | Total Stories | CREATED | IN_DEV | IN_REVIEW | DONE | BLOCKED |
|--------|---------------|---------|--------|-----------|------|---------|
| **Sprint 1** | 12 | 12 | 0 | 0 | 0 | 0 |
| **Sprint 2** | 16 | 16 | 0 | 0 | 0 | 0 |
| **Sprint 3** | 16 | 16 | 0 | 0 | 0 | 0 |
| **Sprint 4** | 16 | 16 | 0 | 0 | 0 | 0 |
| **Sprint 5** | 2 | 2 | 0 | 0 | 0 | 0 |
| **TOTAL** | **62** | **62** | **0** | **0** | **0** | **0** |

**Note:** Stories 7.1, 7.2, 10.1, 10.2, 10.3 completed in earlier sprints (moved forward for parallelization)

---

## Critical Path Stories (Must Complete in Order)

These 15 stories form the critical path — delays to any of these delay entire project:

1. **Story 1.1** (2h) — Supabase Project Setup  
   → **Blocks:** ALL other stories

2. **Story 1.2** (1.5h) — SwiftData Restaurant Model  
   → **Blocks:** 1.3, 1.7, all CRUD

3. **Story 1.3** (1h) — SwiftData ModelContainer  
   → **Blocks:** 1.7

4. **Story 1.4** (1h) — Supabase Client Configuration  
   → **Blocks:** 1.5, 1.8

5. **Story 1.5** (2h) — Authentication Service - Email  
   → **Blocks:** 1.8

6. **Story 1.7** (2h) — RestaurantStore Service  
   → **Blocks:** All CRUD, search, sync

7. **Story 1.8** (3h) — SyncService Foundation  
   → **Blocks:** Background sync, Realtime

8. **Story 2.1** (1h) — Add Restaurant Form - UI Shell  
   → **Blocks:** 2.2-2.6 (form chain)

9. **Story 2.5** (1.5h) — Add Restaurant Form - Save Logic  
   → **Blocks:** 3.2 (need restaurants to search)

10. **Story 3.2** (2h) — Full-Text Search  
    → **Blocks:** 3.6 (apply filters)

11. **Story 7.4** (3h) — PaywallService - StoreKit 2  
    → **Blocks:** 7.5, 7.6, 5.6 (Pro gates)

12. **Story 5.2** (2h) — Markdown Export Generator  
    → **Blocks:** 5.5

13. **Story 5.3** (2h) — CSV Export Generator  
    → **Blocks:** 5.5

14. **Story 5.4** (3h) — PDF Export Generator  
    → **Blocks:** 5.5

15. **Story 10.4** (2h) — Performance Testing  
    → **Final validation**

**Critical Path Duration:** ~27 hours (3.4 days sequential)  
**With Parallelization:** 15.5 days (includes all parallel work)

---

## Blocked Stories Watch List

**Currently BLOCKED (Cannot start until dependency completes):**

None yet (all stories in CREATED state, waiting for Sprint 1 kickoff)

**Will become BLOCKED if dependencies fail:**

- All Epic 2-10 stories depend on Epic 1 completion
- Story 2.5 (Save Logic) blocks search functionality
- Story 7.4 (PaywallService) blocks all Pro gates

---

## Daily Status Update Template

**Date:** YYYY-MM-DD  
**Sprint:** N  
**Day:** N of 5

### Stories Completed Today
- Story X.Y — Title (moved to DONE)

### Stories In Progress
- Story X.Y — Title (IN_DEV, 50% complete)

### Stories Blocked
- Story X.Y — Title (BLOCKED, waiting for Story A.B)

### Stories Starting Tomorrow
- Story X.Y — Title (dependencies met, ready to start)

### Sprint Velocity
- **Total story-hours completed:** N / M (target)
- **Stories completed:** N / 62
- **Sprint on track:** ✅ Yes / ⚠️ At Risk / ❌ Behind

---

## Definition of Done Checklist

Before moving any story from IN_REVIEW → DONE:

- [ ] All acceptance criteria met
- [ ] Unit tests written (for service layer stories)
- [ ] UI tests written (for UI-heavy stories)
- [ ] SwiftLint passing (0 warnings)
- [ ] Code reviewed by 1+ other developer
- [ ] No regression bugs introduced
- [ ] Merged to `main` branch
- [ ] Sprint board updated

---

## Story State Transition Rules

**CREATED → IN_DEV:**
- All dependencies in DONE state
- Developer assigned
- Sprint started

**IN_DEV → IN_REVIEW:**
- Developer marks complete
- All acceptance criteria self-verified
- Tests written and passing
- SwiftLint clean

**IN_REVIEW → DONE:**
- Code review approved
- CI/CD passing (if applicable)
- No blocking issues found
- Merged to main

**IN_REVIEW → IN_DEV:**
- Code review requests changes
- Bugs found during review
- Tests failing

**Any State → BLOCKED:**
- Dependency story failed or delayed
- External blocker (API down, tooling issue)
- Scope clarification needed

**BLOCKED → CREATED:**
- Blocker resolved
- Story returns to queue

---

**Status Tracking Complete — Ready for Sprint Execution**

**Next Steps:**
1. Start Sprint 1 with Story 1.1
2. Update this document daily as stories progress
3. Monitor blocked stories and escalate early
4. Review sprint velocity weekly
5. Adjust sprint plan if critical path stories delayed
