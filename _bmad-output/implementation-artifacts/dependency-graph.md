# Cularis — Story Dependency Graph

**Project:** Cularis — Professional Restaurant Knowledge Base for iOS  
**Total Stories:** 62  
**Last Updated:** 2026-02-28

---

## Graph Legend

```
Story A
    ↓ (blocks)
Story B
    ↓
Story C

Story D ←→ Story E (can run in parallel, no dependencies)
```

**Node Types:**
- **Foundation Node** (red) — Blocks ALL downstream stories
- **Sequential Node** (orange) — Must complete before dependent stories
- **Parallel Node** (green) — Can run concurrently with other parallel nodes
- **Terminal Node** (blue) — No downstream dependencies

---

## Critical Path (Sequential Dependencies)

```
Story 1.1 (Supabase Setup) [FOUNDATION]
    ↓
    ├─→ Story 1.2 (SwiftData Model) [FOUNDATION]
    │       ↓
    │       └─→ Story 1.3 (ModelContainer) [FOUNDATION]
    │               ↓
    │               └─→ Story 1.7 (RestaurantStore) [FOUNDATION]
    │                       ↓
    │                       ├─→ Story 1.8 (SyncService) [FOUNDATION]
    │                       │       ↓
    │                       │       ├─→ Story 9.2 (Background Sync)
    │                       │       └─→ Story 9.3 (Realtime Subscription)
    │                       │               ↓
    │                       │               ├─→ Story 9.4 (Conflict Resolution)
    │                       │               └─→ Story 9.5 (Connection Error Handling)
    │                       │                       ↓
    │                       │                       └─→ Story 9.6 (Offline Mode UI)
    │                       │
    │                       ├─→ Story 2.1 (Add Form UI Shell)
    │                       │       ↓
    │                       │       └─→ Story 2.2 (Basic Info Fields)
    │                       │               ↓
    │                       │               └─→ Story 2.3 (Coverage & Source Fields)
    │                       │                       ↓
    │                       │                       ├─→ Story 2.4 (Notes & Tags)
    │                       │                       │       ↓
    │                       │                       │       └─→ Story 2.5 (Save Logic)
    │                       │                       │               ↓
    │                       │                       │               ├─→ Story 2.6 (Edit Form)
    │                       │                       │               └─→ Story 3.2 (Full-Text Search)
    │                       │                       │                       ↓
    │                       │                       │                       └─→ Story 3.6 (Apply Filters)
    │                       │                       │                               ↓
    │                       │                       │                               └─→ Story 3.8 (Empty States - No Results)
    │                       │                       │
    │                       │                       └─→ Story 4.1 (Source Type Picker)
    │                       │                               ↓
    │                       │                               ├─→ Story 4.2 (Source Detail Field)
    │                       │                               └─→ Story 4.4 (Filter by Source)
    │                       │
    │                       └─→ Story 2.8 (Delete with Confirmation)
    │
    └─→ Story 1.4 (Supabase Client) [FOUNDATION]
            ↓
            └─→ Story 1.5 (Email Auth) [FOUNDATION]
                    ↓
                    ├─→ Story 1.6 (Apple Sign In)
                    ├─→ Story 1.8 (SyncService) [already shown above]
                    └─→ Story 8.2 (Sign Out Flow)
```

---

## Parallel Execution Groups

### Sprint 1: Foundation (Wave Analysis)

#### Wave 1 (After 1.1 completes) — 3 Parallel Stories
```
Story 1.1 (Supabase Setup) [COMPLETED FIRST, 2h]
    ↓
    ├─→ Story 1.2 (SwiftData Model) [1.5h] ←→ Parallel
    ├─→ Story 1.4 (Supabase Client) [1h] ←→ Parallel
    └─→ Story 7.1 (Onboarding WHY) [1.5h] ←→ Parallel (no dependencies)
```

#### Wave 2 (After Wave 1) — 4 Parallel Stories
```
Story 1.2 DONE
    ↓
    └─→ Story 1.3 (ModelContainer) [1h]

Story 1.4 DONE
    ↓
    └─→ Story 1.5 (Email Auth) [2h]

Story 7.1 DONE
    ↓
    └─→ Story 7.2 (Onboarding HOW) [1.5h]

Story 10.3 (Empty States - Zero) [1h] ←→ Parallel (no dependencies)
```

#### Wave 3 (After Wave 2) — 3 Parallel Stories
```
Story 1.3 DONE + Story 1.2 DONE
    ↓
    └─→ Story 1.7 (RestaurantStore) [2h]

Story 1.5 DONE
    ↓
    └─→ Story 1.6 (Apple Sign In) [2h]

Story 2.7 (Restaurant Detail View) [2h] ←→ Parallel (needs 1.2 only)
```

#### Wave 4 (After Wave 3) — 1 Sequential Story
```
Story 1.7 DONE + Story 1.5 DONE
    ↓
    └─→ Story 1.8 (SyncService) [3h]
```

**Sprint 1 Total Duration:** ~8 hours (with 3-4 concurrent developers)

---

### Sprint 2: CRUD & UI (Parallelization Strategy)

#### Group A: Add Restaurant Form Chain (Sequential)
```
Story 2.1 (Form UI Shell) [1h]
    ↓
Story 2.2 (Basic Info) [2h]
    ↓
Story 2.3 (Coverage & Source) [1.5h]
    ↓
Story 2.4 (Notes & Tags) [1.5h]
    ↓
Story 2.5 (Save Logic) [1.5h]
    ↓
Story 2.6 (Edit Form) [1h]

Total Sequential Time: 9.5 hours
```

#### Parallel Groups (Can Run Alongside Group A)
```
Group B: Deletion
    Story 2.8 (Delete) [1.5h] — depends on 2.7 (already done in Sprint 1)

Group C: Source Attribution
    Story 4.1 (Source Picker) [1h] — depends on 2.3
        ↓
    Story 4.2 (Source Detail) [1h]
    
    Story 4.3 (Source Icon) [1h] — no dependencies

Group D: Settings
    Story 8.1 (Settings UI) [2h] — no dependencies
        ↓
    Story 8.2 (Sign Out) [1h] — depends on 8.1 + 1.5 (already done)

Group E: Search Foundation
    Story 3.1 (Search Bar UI) [1h] — no dependencies

Group F: Loading States
    Story 10.1 (Skeleton Screens) [2h] — no dependencies
    Story 10.2 (Error Handling) [2h] — no dependencies

Group G: Paywall UI
    Story 7.3 (Paywall UI) [2h] — no dependencies
```

**Sprint 2 Parallelization:**
- **Developer 1:** Group A (form chain) — 9.5h sequential
- **Developer 2:** Groups B + C — 4.5h total
- **Developer 3:** Groups D + E — 4h total
- **Developer 4:** Group F — 4h total
- **Developer 5:** Group G — 2h total

**Sprint 2 Total Duration:** ~10 hours (with 5 concurrent developers)

---

### Sprint 3: Search, Filtering & Paywall

#### Group A: Search & Filter Chain (Sequential)
```
Story 3.2 (Full-Text Search) [2h] — depends on 3.1 (done Sprint 2), 2.5 (done Sprint 2)
    ↓
Story 3.6 (Apply Filters) [1.5h] — depends on 3.2 + 3.5
    ↓
Story 3.8 (Empty States - No Results) [1h]

Story 3.3 (Filter Button) [1h] — no dependencies
    ↓
Story 3.4 (Filter Sheet - Coverage) [2h]
    ↓
Story 3.5 (Filter Sheet - All Sections) [2h]
    ↓
Story 3.6 (Apply Filters) [already in chain above]

Story 3.7 (Sort Options) [1.5h] — no dependencies

Total Sequential Time: 11h (longest path: 3.3 → 3.4 → 3.5 → 3.6 → 3.8 = 8.5h)
```

#### Parallel Groups
```
Group B: Source Filter
    Story 4.4 (Filter by Source) [1h] — depends on 3.5 + 4.1 (both done Sprint 2)

Group C: Paywall Service
    Story 7.4 (PaywallService - StoreKit 2) [3h] — no dependencies
        ↓
    Story 7.5 (Purchase Flow) [2h] — depends on 7.3 (done Sprint 2) + 7.4
    
    Story 7.6 (Pro Gate Logic) [1.5h] — depends on 7.4

Group D: Settings Advanced
    Story 8.3 (Subscription Management) [1h] — depends on 8.1 (done Sprint 2) + 7.4

Group E: Export Generators (All Parallel)
    Story 5.1 (Export Sheet UI) [1.5h] — no dependencies
    Story 5.2 (Markdown Export) [2h] — no dependencies
    Story 5.3 (CSV Export) [2h] — no dependencies
    Story 5.4 (PDF Export) [3h] — no dependencies
```

**Sprint 3 Parallelization:**
- **Developer 1:** Group A (search/filter chain) — 11h sequential (longest)
- **Developer 2:** Group C (PaywallService → 7.5 → 7.6) — 6.5h sequential
- **Developer 3:** Story 5.2 + 5.3 — 4h total
- **Developer 4:** Story 5.4 + 5.1 — 4.5h total
- **Developer 5:** Group B + D — 2h total
- **Developer 6:** Story 3.7 — 1.5h

**Sprint 3 Total Duration:** ~11 hours (with 6 concurrent developers)

---

### Sprint 4: Export, Bulk Ops, Sync

#### Group A: Export Integration (Sequential)
```
Story 5.5 (Export Share Sheet) [1.5h] — depends on 5.2 + 5.3 + 5.4 (all done Sprint 3)
    ↓
Story 5.6 (Pro Gate on Export) [1h] — depends on 5.1 + 7.4 (both done Sprint 3)

Total: 2.5h
```

#### Group B: Bulk Operations Chain
```
Story 6.1 (Multi-Select UI) [2h] — no dependencies
    ↓
    ├─→ Story 6.2 (Batch Tag) [2h] ←→ Parallel
    ├─→ Story 6.3 (Batch Status) [2h] ←→ Parallel
    └─→ Story 6.4 (Batch Delete) [2h] ←→ Parallel
            ↓
            ├─→ Story 6.5 (Error Handling) [2h] ←→ Parallel
            └─→ Story 6.6 (Progress Indicators) [2h] ←→ Parallel

Total Sequential: 6h (6.1 → 6.2 → 6.5)
```

#### Group C: Settings Final
```
Story 8.4 (Export Defaults) [2h] — depends on 8.1 + 5.1 (both done Sprint 3)
```

#### Group D: Sync & Offline (Parallel to Groups A-C)
```
Story 9.1 (SwiftData Cache Setup) [1h] — depends on 1.2 + 1.7 (done Sprint 1)

Story 9.2 (Background Sync) [2h] — depends on 1.8 (done Sprint 1)

Story 9.3 (Realtime Subscription) [3h] — depends on 1.8 (done Sprint 1)
    ↓
    ├─→ Story 9.4 (Conflict Resolution) [1.5h] ←→ Parallel
    └─→ Story 9.5 (Connection Error Handling) [2h] ←→ Parallel
            ↓
            └─→ Story 9.6 (Offline Mode UI) [1.5h]

Total Sequential: 8h (9.3 → 9.5 → 9.6)
```

**Sprint 4 Parallelization:**
- **Developer 1:** Group D (sync chain) — 8h sequential (longest)
- **Developer 2:** Group B (bulk ops chain) — 6h sequential
- **Developer 3:** Story 6.3 (parallel to 6.2) + 6.6 (parallel to 6.5) — 4h total
- **Developer 4:** Story 6.4 (parallel to 6.2/6.3) — 2h
- **Developer 5:** Group A (export integration) — 2.5h
- **Developer 6:** Group C (settings final) — 2h
- **Developer 7:** Story 9.1 + 9.2 (parallel to 9.3 chain) — 3h
- **Developer 8:** Story 9.4 (parallel to 9.5) — 1.5h

**Sprint 4 Total Duration:** ~8 hours (with 8 concurrent developers)

---

### Sprint 5: Polish & Performance

#### Final Stories
```
Story 10.4 (Performance Testing) [2h] — depends on ALL prior stories

All other Sprint 5 stories already completed in earlier sprints:
    ✅ Story 7.1 (Sprint 1)
    ✅ Story 7.2 (Sprint 1)
    ✅ Story 7.3 (Sprint 2)
    ✅ Story 10.1 (Sprint 2)
    ✅ Story 10.2 (Sprint 2)
    ✅ Story 10.3 (Sprint 1)
```

**Sprint 5 Total Duration:** ~2 hours (performance testing + bug fixes)

---

## Dependency Matrix (Story → Blocks)

| Story | Blocks Stories | Can Run Parallel To |
|-------|----------------|---------------------|
| **1.1** | ALL (foundation) | None (must complete first) |
| **1.2** | 1.3, 1.7, 2.7, all Epic 2 | 1.4, 7.1 |
| **1.3** | 1.7 | 1.4, 1.5, 7.1, 7.2 |
| **1.4** | 1.5, 1.8 | 1.2, 7.1 |
| **1.5** | 1.6, 1.8, 8.2 | 1.3, 2.7, 7.2 |
| **1.6** | None | 1.7, 2.7 |
| **1.7** | 1.8, all Epic 2-3, 9.1 | 1.6, 2.7 |
| **1.8** | 9.2, 9.3 | Epic 2 stories, 7.1-7.3 |
| **2.1** | 2.2 | 2.7, 2.8, 3.1, 4.3, 7.3, 8.1, 10.1-10.3 |
| **2.2** | 2.3 | 2.7, 2.8, 3.1, 4.3, 7.3, 8.1, 10.1-10.3 |
| **2.3** | 2.4, 4.1 | 2.7, 2.8, 3.1, 4.3, 7.3, 8.1, 10.1-10.3 |
| **2.4** | 2.5 | 2.7, 2.8, 3.1, 4.2, 4.3, 7.3, 8.1, 10.1-10.3 |
| **2.5** | 2.6, 3.2 | 2.7, 2.8, 4.2, 4.3, 7.3, 8.1, 10.1-10.3 |
| **2.6** | None | 2.8, 3.1, 4.3, 7.3, 8.1, 10.1-10.3 |
| **2.7** | 2.8 | 1.6, 1.7, 2.1-2.6, 3.1, 4.1-4.3, 7.1-7.3, 8.1 |
| **2.8** | None | 3.1, 4.1-4.3, 7.3, 8.1, 10.1-10.3 |
| **3.1** | 3.2 | All Epic 2, 4, 7, 8, 10 |
| **3.2** | 3.6 | 3.3, 3.7, 4.4, 5.1-5.4, 7.4 |
| **3.3** | 3.4 | 3.2, 3.7, 4.4, 5.1-5.4, 7.4 |
| **3.4** | 3.5 | 3.2, 3.7, 4.4, 5.1-5.4, 7.4 |
| **3.5** | 3.6, 4.4 | 3.2, 3.7, 5.1-5.4, 7.4 |
| **3.6** | 3.8 | 3.7, 4.4, 5.1-5.4, 7.4 |
| **3.7** | None | All Sprint 3 stories |
| **3.8** | None | 4.4, 5.1-5.4, 7.4-7.6 |
| **4.1** | 4.2, 4.4 | 2.8, 3.1, 4.3, 7.3, 8.1 |
| **4.2** | None | 2.6-2.8, 3.1, 4.3, 7.3, 8.1 |
| **4.3** | None | All Sprint 2 stories |
| **4.4** | None | 3.7-3.8, 5.1-5.4, 7.4-7.6 |
| **5.1** | 5.6, 8.4 | 5.2-5.4, 7.4 |
| **5.2** | 5.5 | 5.1, 5.3-5.4, 7.4 |
| **5.3** | 5.5 | 5.1-5.2, 5.4, 7.4 |
| **5.4** | 5.5 | 5.1-5.3, 7.4 |
| **5.5** | None | 5.6, 6.1-6.4, 8.4, 9.1-9.3 |
| **5.6** | None | 6.1-6.4, 8.4, 9.1-9.3 |
| **6.1** | 6.2-6.4 | 5.5-5.6, 8.4, 9.1-9.3 |
| **6.2** | 6.5-6.6 | 6.3-6.4, 8.4, 9.1-9.3 |
| **6.3** | 6.5-6.6 | 6.2, 6.4, 8.4, 9.1-9.3 |
| **6.4** | 6.5-6.6 | 6.2-6.3, 8.4, 9.1-9.3 |
| **6.5** | None | 6.6, 8.4, 9.1-9.6 |
| **6.6** | None | 6.5, 8.4, 9.1-9.6 |
| **7.1** | 7.2 | 1.2, 1.4, 10.3 |
| **7.2** | None | 1.5-1.7, 2.7, 10.3 |
| **7.3** | 7.5 | All Sprint 2 stories |
| **7.4** | 7.5-7.6, 5.6, 8.3 | 3.2-3.8, 5.1-5.4 |
| **7.5** | None | 7.6, 5.1-5.4, 3.7-3.8 |
| **7.6** | None | 7.5, 5.1-5.4, 3.7-3.8 |
| **8.1** | 8.2-8.4 | All Sprint 2 stories |
| **8.2** | None | All Sprint 2 stories |
| **8.3** | None | 3.7-3.8, 5.1-5.6, 7.5-7.6 |
| **8.4** | None | All Sprint 4 stories |
| **9.1** | None | 9.2-9.3, 5.5-5.6, 6.1-6.4 |
| **9.2** | None | 9.1, 9.3, 5.5-5.6, 6.1-6.4 |
| **9.3** | 9.4-9.5 | 9.1-9.2, 5.5-5.6, 6.1-6.4 |
| **9.4** | None | 9.2, 9.5-9.6, 6.5-6.6 |
| **9.5** | 9.6 | 9.2, 9.4, 6.5-6.6 |
| **9.6** | None | 6.5-6.6 |
| **10.1** | None | All Sprint 2 stories |
| **10.2** | None | All Sprint 2 stories |
| **10.3** | None | 1.2, 1.4, 7.1 |
| **10.4** | None | Must complete after ALL other stories |

---

## Parallelization Opportunities by Sprint

### Sprint 1: 3-4 Concurrent Stories Maximum
- **Wave 1:** 3 parallel (1.2, 1.4, 7.1)
- **Wave 2:** 4 parallel (1.3, 1.5, 7.2, 10.3)
- **Wave 3:** 3 parallel (1.6, 1.7, 2.7)
- **Wave 4:** 1 sequential (1.8)

### Sprint 2: 8 Concurrent Stories Maximum
- **Group A (sequential chain):** 2.1 → 2.2 → 2.3 → 2.4 → 2.5 → 2.6
- **Groups B-G (parallel):** 2.8, 3.1, 4.1-4.3, 7.3, 8.1-8.2, 10.1-10.2

### Sprint 3: 8 Concurrent Stories Maximum
- **Group A (sequential chain):** 3.3 → 3.4 → 3.5 → 3.6 → 3.8
- **Groups B-E (parallel):** 3.2, 3.7, 4.4, 5.1-5.4, 7.4-7.6, 8.3

### Sprint 4: 8 Concurrent Stories Maximum
- **Group A (sequential):** 5.5 → 5.6
- **Group B (sequential chain):** 6.1 → 6.2/6.3/6.4 → 6.5/6.6
- **Group D (sequential chain):** 9.3 → 9.4/9.5 → 9.6
- **Parallel:** 9.1-9.2, 8.4

### Sprint 5: 1 Story
- **Final testing:** 10.4 (after all others complete)

---

## Bottleneck Analysis

### Most Blocking Stories (High Impact on Project Velocity)
1. **Story 1.1** (Supabase Setup) — Blocks ALL 61 other stories  
   → **Risk:** If delayed by 1 day, entire project delays by 1 day

2. **Story 1.7** (RestaurantStore) — Blocks 40+ stories (all CRUD, search, sync)  
   → **Risk:** Critical path bottleneck, allocate best developer

3. **Story 2.5** (Save Logic) — Blocks search functionality (3.2)  
   → **Risk:** Search feature delayed if this story delayed

4. **Story 7.4** (PaywallService) — Blocks all Pro gates (5.6, 7.5-7.6)  
   → **Risk:** Revenue features blocked if StoreKit integration fails

5. **Story 1.8** (SyncService) — Blocks all Epic 9 stories (sync/offline)  
   → **Risk:** Multi-device sync delayed if sync service delayed

### Least Blocking Stories (Low Impact, Can Delay Without Project Impact)
- Story 3.7 (Sort Options) — no downstream dependencies
- Story 4.3 (Source Icon) — no downstream dependencies
- Story 10.1-10.3 (Polish stories) — no downstream dependencies
- Story 7.1-7.2 (Onboarding) — no downstream dependencies

**Strategy:** Prioritize high-blocking stories in daily standups. Low-blocking stories can absorb buffer time.

---

## Risk Mitigation: Dependency Chains

### Longest Sequential Chain (Critical Path)
```
1.1 → 1.4 → 1.5 → 1.8 → 9.3 → 9.5 → 9.6
(2h + 1h + 2h + 3h + 3h + 2h + 1.5h = 14.5 hours sequential)
```

**Risk:** Any delay in this chain delays sync feature completion.

**Mitigation:**
- Assign most experienced developer to Story 1.8 (SyncService)
- Allocate extra buffer time (4h instead of 3h) for Story 9.3 (Realtime)
- Daily check-ins on sync chain progress

### Second Longest Chain (CRUD → Search)
```
1.1 → 1.2 → 1.3 → 1.7 → 2.1 → 2.2 → 2.3 → 2.4 → 2.5 → 3.2 → 3.6 → 3.8
(2h + 1.5h + 1h + 2h + 1h + 2h + 1.5h + 1.5h + 1.5h + 2h + 1.5h + 1h = 18.5 hours sequential)
```

**Risk:** Search feature (core value prop) delayed if form chain delayed.

**Mitigation:**
- Keep form stories small (1-2h each, no scope creep)
- Use pre-built SwiftUI components (no custom form controls)
- Parallel-track search UI (3.1) in Sprint 2 to unblock 3.2 early

---

## Dependency Violation Alerts

**Watch for these anti-patterns:**

### ❌ Starting a story before dependencies complete
Example: Starting Story 2.5 (Save Logic) before Story 2.4 (Notes & Tags) is DONE.

**Consequence:** Rework required, acceptance criteria incomplete.

### ❌ Assuming parallel stories can share code
Example: Story 6.2 (Batch Tag) and 6.3 (Batch Status) both modify `BulkOperationsService.swift`.

**Consequence:** Merge conflicts, integration testing delays.

**Solution:** Assign both stories to same developer, or coordinate file ownership.

### ❌ Delaying foundation stories to "parallelize"
Example: Starting Epic 2 stories before Story 1.7 (RestaurantStore) is DONE.

**Consequence:** Mocked services, no real CRUD, rework required.

**Solution:** Never start Epic 2+ until Sprint 1 foundation complete.

---

## Definition of "Dependencies Met"

A story's dependencies are met when:

✅ All dependency stories are in **DONE** state (not IN_REVIEW)  
✅ Merged to `main` branch (no feature branches pending)  
✅ Tests passing in CI/CD  
✅ No blocking bugs introduced

**Example:**
- Story 2.5 (Save Logic) depends on Story 2.4 (Notes & Tags)
- Story 2.4 is IN_REVIEW (code review pending)
- **Story 2.5 cannot start yet** (dependency not DONE)

---

## Dependency Graph Validation Checklist

Before starting any sprint:

- [ ] All foundation stories (Epic 1) complete and merged
- [ ] No story starts before dependencies are DONE
- [ ] Parallel stories assigned to different developers (avoid merge conflicts)
- [ ] Critical path stories have buffer time allocated
- [ ] High-blocking stories assigned to senior developers
- [ ] Daily standup reviews dependency chain progress

---

**Dependency Graph Complete — Ready for Execution**

**Next Steps:**
1. Print this graph and display in team workspace
2. Daily standup: review critical path progress
3. Weekly: update parallelization strategy based on actual velocity
4. Escalate immediately if any critical path story delays >4 hours
5. Use low-blocking stories as buffer when critical path ahead of schedule
