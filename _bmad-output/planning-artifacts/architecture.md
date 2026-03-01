# Cularis — Technical Architecture

**Project ID:** restaurant-watchlist-2026-02-24-2332  
**Date:** 2026-02-28  
**Platform:** iOS  
**Architect:** Winston  
**iOS Min Version:** 18.0  
**Swift Version:** 6.0

---

## 1. Tech Stack

### Core Platform
| Layer | Choice | Rationale |
|-------|--------|-----------|
| **Language** | Swift 6.0 | Factory default. Strict concurrency enabled for thread safety. |
| **Framework** | SwiftUI | Factory default. Declarative UI, native animations, iOS 18+ feature support. |
| **Architecture** | MVVM with `@Observable` | iOS 17+ pattern. `@Observable` ViewModels (not `ObservableObject`), `@State` for owned ViewModels. |
| **Min OS Version** | iOS 18.0 | Factory default. ~90%+ adoption as of Feb 2026. Enables latest SwiftUI APIs. |
| **Package Manager** | SPM (Swift Package Manager) | Factory default. No CocoaPods/Carthage. |
| **Project Generator** | XcodeGen | Factory default. `project.yml` → `.xcodeproj`. Never edit `.pbxproj` directly. |
| **Linting** | SwiftLint | Factory default. Installed globally via Homebrew + SPM build tool plugin. |

### Backend & Services

**Supabase Backend — REQUIRED**

The PRD explicitly specifies: "Cloud Sync — Supabase backend for data storage, real-time sync across iPhone ↔ iPad, auth via Supabase (email + Apple Sign In)."

| Service | Choice | Rationale |
|---------|--------|-----------|
| **Backend** | Supabase | PRD-specified requirement for cloud sync, cross-device data storage, full-text search. |
| **Database** | Postgres (via Supabase) | Factory default for Supabase backend. Full-text search for restaurant name/notes/tags. |
| **Auth** | Supabase Auth | PRD requirement: email + Apple Sign In. Supabase Auth supports both. |
| **Client SDK** | `supabase-swift` (v2.0+) via SPM | Factory default for Supabase iOS integration. |
| **Real-time Sync** | Supabase Realtime | PRD requirement: real-time sync across devices. |
| **RLS (Row-Level Security)** | Enabled | PRD requirement: users can only read/write their own restaurant records. |

**Local Data Layer**

| Layer | Choice | Rationale |
|-------|--------|-----------|
| **Local Cache** | SwiftData | Factory default. Offline mode support, local-first CRUD. |
| **Preferences** | UserDefaults | Factory default. Feature flags, last-seen state, onboarding completion. |
| **Secrets** | Keychain (native) | Factory default. Store auth tokens, no third-party wrapper needed. |

**Payments & Analytics**

| Service | Choice | Rationale |
|---------|--------|-----------|
| **Payments** | StoreKit 2 (native) | Factory default. Apple IAP requirement for digital subscriptions. `Product.products()`, `product.purchase()`, `Transaction.currentEntitlements`. |
| **Analytics** | None (MVP) | Factory default. Add post-launch if needed. |
| **Crash Reporting** | None (MVP) | Factory default. Xcode Organizer for TestFlight builds. |

### Testing

| Layer | Choice | Rationale |
|-------|--------|-----------|
| **Unit Tests** | Swift Testing | Factory default. `@Test`, `@Suite`, `#expect` — not XCTest. |
| **UI Tests** | XCUITest | Factory default. `XCUIApplication`, accessibility identifiers. |
| **Test Runner** | `xcodebuild test` | Factory default via XcodeBuildMCP or CLI. |
| **Simulator** | iPhone 17 | Factory default device for test runs. |

### Configuration

- **Environment Variables:** None for iOS. Configuration in `Services/Config.swift`.
- **API Keys:** Supabase URL + anon key injected via `.xcconfig` files (excluded from git).
- **Bundle ID:** `com.kellyclaudeai.cularis` (from PRD)
- **Product IDs:**
  - `com.kellyclaudeai.cularis.weekly`
  - `com.kellyclaudeai.cularis.monthly`
  - `com.kellyclaudeai.cularis.annual`

---

## 2. Data Models

### Supabase Schema

**`restaurants` table:**

```sql
CREATE TABLE restaurants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    cuisine_types TEXT[] DEFAULT '{}',
    neighborhood TEXT,
    city TEXT NOT NULL,
    coverage_status TEXT NOT NULL DEFAULT 'want-to-visit' 
        CHECK (coverage_status IN ('want-to-visit', 'visited', 'reviewed', 'published')),
    source_type TEXT 
        CHECK (source_type IN ('friend', 'newsletter', 'instagram', 'tiktok', 'press-trip', 'other')),
    source_detail TEXT,
    editorial_notes TEXT,
    tags TEXT[] DEFAULT '{}',
    date_saved TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_restaurants_user_id ON restaurants(user_id);
CREATE INDEX idx_restaurants_date_saved ON restaurants(date_saved DESC);
CREATE INDEX idx_restaurants_coverage_status ON restaurants(coverage_status);
CREATE INDEX idx_restaurants_search ON restaurants USING gin(to_tsvector('english', 
    coalesce(name, '') || ' ' || coalesce(editorial_notes, '') || ' ' || 
    coalesce(array_to_string(tags, ' '), '')));

-- Row-Level Security
ALTER TABLE restaurants ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own restaurants"
    ON restaurants FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own restaurants"
    ON restaurants FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own restaurants"
    ON restaurants FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own restaurants"
    ON restaurants FOR DELETE
    USING (auth.uid() = user_id);

-- Updated timestamp trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_restaurants_updated_at
    BEFORE UPDATE ON restaurants
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
```

### SwiftData Models (Local Cache)

**`Restaurant.swift`:**

```swift
import SwiftData
import Foundation

@Model
final class Restaurant {
    @Attribute(.unique) var id: UUID
    var userId: UUID
    var name: String
    var cuisineTypes: [String]
    var neighborhood: String?
    var city: String
    var coverageStatus: CoverageStatus
    var sourceType: SourceType?
    var sourceDetail: String?
    var editorialNotes: String?
    var tags: [String]
    var dateSaved: Date
    var createdAt: Date
    var updatedAt: Date
    
    // Sync metadata
    var lastSyncedAt: Date?
    var needsSync: Bool
    
    init(
        id: UUID = UUID(),
        userId: UUID,
        name: String,
        cuisineTypes: [String] = [],
        neighborhood: String? = nil,
        city: String,
        coverageStatus: CoverageStatus = .wantToVisit,
        sourceType: SourceType? = nil,
        sourceDetail: String? = nil,
        editorialNotes: String? = nil,
        tags: [String] = [],
        dateSaved: Date = Date(),
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.cuisineTypes = cuisineTypes
        self.neighborhood = neighborhood
        self.city = city
        self.coverageStatus = coverageStatus
        self.sourceType = sourceType
        self.sourceDetail = sourceDetail
        self.editorialNotes = editorialNotes
        self.tags = tags
        self.dateSaved = dateSaved
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.needsSync = true
    }
}

enum CoverageStatus: String, Codable {
    case wantToVisit = "want-to-visit"
    case visited = "visited"
    case reviewed = "reviewed"
    case published = "published"
}

enum SourceType: String, Codable {
    case friend = "friend"
    case newsletter = "newsletter"
    case instagram = "instagram"
    case tiktok = "tiktok"
    case pressTrip = "press-trip"
    case other = "other"
}
```

### Relationships

- **User → Restaurants:** One-to-many. Each user owns 0-N restaurant records.
- **No foreign keys between restaurants.** Each restaurant is an independent record.

### Data Flow

```
User Action (CRUD)
    ↓
ViewModel (business logic)
    ↓
RestaurantStore (service layer)
    ↓
SwiftData (local cache — write immediately)
    ↓
SyncService (background sync every 30s if online)
    ↓
Supabase (cloud persistence)
    ↓
Supabase Realtime (notify other devices)
    ↓
Other device receives update → SyncService → SwiftData → UI refresh
```

**Conflict Resolution:** Last-write-wins. Server `updated_at` timestamp is authoritative.

---

## 3. State Management

### Pattern: MVVM with `@Observable`

All ViewModels use `@Observable` (iOS 17+), not `ObservableObject` + `@Published`.

**Example: `HomeViewModel.swift`**

```swift
import SwiftUI
import Observation

@Observable
final class HomeViewModel {
    // State
    var restaurants: [Restaurant] = []
    var isLoading = false
    var error: Error?
    var searchText = ""
    var activeFilters = RestaurantFilters()
    var sortOption: SortOption = .dateSavedDesc
    
    // Dependencies
    private let store: RestaurantStore
    private let syncService: SyncService
    
    init(store: RestaurantStore = .shared, syncService: SyncService = .shared) {
        self.store = store
        self.syncService = syncService
    }
    
    // Computed
    var filteredRestaurants: [Restaurant] {
        restaurants
            .filter { matches(restaurant: $0, filters: activeFilters, search: searchText) }
            .sorted(by: sortOption.comparator)
    }
    
    // Actions
    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            restaurants = try await store.fetchAll()
        } catch {
            self.error = error
        }
    }
    
    func refresh() async {
        await syncService.syncNow()
        await load()
    }
    
    func delete(_ restaurant: Restaurant) async {
        do {
            try await store.delete(restaurant)
            restaurants.removeAll { $0.id == restaurant.id }
        } catch {
            self.error = error
        }
    }
    
    private func matches(restaurant: Restaurant, filters: RestaurantFilters, search: String) -> Bool {
        // Filter logic (coverage status, cuisine, city, source, tags)
        // Search logic (full-text across name, notes, tags)
    }
}
```

**View Integration:**

```swift
struct HomeView: View {
    @State private var vm = HomeViewModel()
    
    var body: some View {
        NavigationStack {
            List(vm.filteredRestaurants) { restaurant in
                RestaurantRow(restaurant: restaurant)
            }
            .searchable(text: $vm.searchText)
            .task { await vm.load() }
            .refreshable { await vm.refresh() }
        }
    }
}
```

### Shared State (Environment)

**Subscription/Paywall State:**

```swift
// Injected at app root
@Environment(PaywallService.self) private var paywallService

// In app entry point:
@main
struct CularisApp: App {
    @State private var paywallService = PaywallService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(paywallService)
                .task {
                    await paywallService.checkEntitlements()
                }
        }
    }
}
```

### ViewModel Lifecycle

- **Creation:** `@State private var vm = HomeViewModel()` in View
- **Dependencies:** Injected via initializer (default to `.shared` for ease of testing)
- **Cleanup:** Automatic when View deallocates
- **Testing:** ViewModels are pure Swift classes — test without SwiftUI

---

## 4. File Structure

```
Cularis/
├── project.yml                          # XcodeGen spec (source of truth)
├── Cularis/
│   ├── CularisApp.swift                 # @main entry point
│   ├── ContentView.swift                # Root navigation
│   │
│   ├── Models/
│   │   ├── Restaurant.swift             # @Model SwiftData + Codable for Supabase
│   │   ├── CoverageStatus.swift         # Enum
│   │   ├── SourceType.swift             # Enum
│   │   ├── RestaurantFilters.swift      # Filter state struct
│   │   └── SortOption.swift             # Sort enum
│   │
│   ├── ViewModels/
│   │   ├── HomeViewModel.swift          # Restaurant list + search/filter
│   │   ├── RestaurantDetailViewModel.swift
│   │   ├── RestaurantFormViewModel.swift # Add/Edit form
│   │   ├── ExportViewModel.swift        # Export sheet
│   │   └── SettingsViewModel.swift
│   │
│   ├── Views/
│   │   ├── Home/
│   │   │   ├── HomeView.swift           # Main list
│   │   │   ├── RestaurantRow.swift      # List item
│   │   │   └── FilterSheet.swift        # Filter UI
│   │   ├── Restaurant/
│   │   │   ├── RestaurantDetailView.swift
│   │   │   └── RestaurantFormView.swift # Add/Edit form
│   │   ├── Export/
│   │   │   └── ExportSheet.swift        # Format picker + share
│   │   ├── Paywall/
│   │   │   ├── OnboardingView.swift     # 3-screen flow
│   │   │   └── PaywallView.swift        # Subscription tiers
│   │   ├── Settings/
│   │   │   └── SettingsView.swift
│   │   └── Components/
│   │       ├── StatusBadge.swift        # Coverage status badge
│   │       ├── SourceIcon.swift         # Source attribution icon
│   │       └── LoadingView.swift        # Skeleton/spinner
│   │
│   ├── Services/
│   │   ├── Config.swift                 # Supabase URL, anon key
│   │   ├── RestaurantStore.swift        # CRUD + sync orchestration
│   │   ├── SyncService.swift            # Background sync (SwiftData ↔ Supabase)
│   │   ├── PaywallService.swift         # StoreKit 2 entitlement + purchase
│   │   ├── ExportService.swift          # Markdown/CSV/PDF generators
│   │   └── AuthService.swift            # Supabase Auth wrapper
│   │
│   └── Resources/
│       ├── Assets.xcassets               # App icon, colors, images
│       └── Info.plist
│
├── CularisTests/
│   ├── RestaurantStoreTests.swift       # Unit tests for service layer
│   ├── HomeViewModelTests.swift         # Unit tests for ViewModels
│   ├── ExportServiceTests.swift
│   └── SyncServiceTests.swift
│
├── CularisUITests/
│   ├── OnboardingUITests.swift          # E2E onboarding flow
│   ├── RestaurantCRUDUITests.swift      # E2E add/edit/delete
│   ├── SearchFilterUITests.swift        # E2E search + filter
│   ├── ExportUITests.swift              # E2E export (gated by Pro)
│   └── PaywallUITests.swift             # E2E paywall + subscription
│
├── _bmad-output/                        # BMAD artifacts (stories, design, etc.)
├── platform.yaml                        # Platform config
└── project-state.json                   # Project metadata
```

### XcodeGen `project.yml` Structure

```yaml
name: Cularis
options:
  bundleIdPrefix: com.kellyclaudeai
  deploymentTarget:
    iOS: "18.0"
  
settings:
  SWIFT_VERSION: "6.0"
  MARKETING_VERSION: "1.0"
  CURRENT_PROJECT_VERSION: "1"

targets:
  Cularis:
    type: application
    platform: iOS
    sources:
      - Cularis
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.kellyclaudeai.cularis
        INFOPLIST_FILE: Cularis/Resources/Info.plist
    dependencies:
      - package: Supabase
        product: Supabase
    scheme:
      testTargets:
        - CularisTests
        - CularisUITests
  
  CularisTests:
    type: bundle.unit-test
    platform: iOS
    sources:
      - CularisTests
    dependencies:
      - target: Cularis
  
  CularisUITests:
    type: bundle.ui-testing
    platform: iOS
    sources:
      - CularisUITests
    dependencies:
      - target: Cularis

packages:
  Supabase:
    url: https://github.com/supabase/supabase-swift
    from: "2.0.0"
```

---

## 5. Integration Dependency Map

### Internal Service Dependencies

```
HomeView
    → HomeViewModel
        → RestaurantStore
            → SwiftData ModelContext (local cache)
            → SyncService
                → Supabase Client (database operations)
        → PaywallService (for record count gate)

RestaurantFormView
    → RestaurantFormViewModel
        → RestaurantStore
            → SwiftData ModelContext
            → SyncService
                → Supabase Client

ExportSheet
    → ExportViewModel
        → ExportService (Markdown/CSV/PDF generators)
        → PaywallService (gate export feature)

PaywallView
    → PaywallService
        → StoreKit 2 (Product.products(), product.purchase(), Transaction.currentEntitlements)

OnboardingView
    → No service dependencies (static UI)

SettingsView
    → SettingsViewModel
        → AuthService
            → Supabase Auth (signOut)
        → PaywallService (subscription tier display)
```

### External API Calls

**Supabase API Endpoints (via `supabase-swift` SDK):**

| Operation | Endpoint | Auth | RLS |
|-----------|----------|------|-----|
| **Fetch all restaurants** | `GET /rest/v1/restaurants?user_id=eq.{uid}` | Bearer token | ✅ |
| **Create restaurant** | `POST /rest/v1/restaurants` | Bearer token | ✅ |
| **Update restaurant** | `PATCH /rest/v1/restaurants?id=eq.{id}` | Bearer token | ✅ |
| **Delete restaurant** | `DELETE /rest/v1/restaurants?id=eq.{id}` | Bearer token | ✅ |
| **Full-text search** | `GET /rest/v1/rpc/search_restaurants?query={text}` | Bearer token | ✅ |
| **Sign in (email)** | `POST /auth/v1/token?grant_type=password` | API key | N/A |
| **Sign in (Apple)** | `POST /auth/v1/token?grant_type=id_token` | API key | N/A |
| **Sign out** | `POST /auth/v1/logout` | Bearer token | N/A |
| **Realtime subscription** | WebSocket `/realtime/v1/websocket` | Bearer token | ✅ |

**Full-text search RPC function (Supabase):**

```sql
CREATE OR REPLACE FUNCTION search_restaurants(query TEXT)
RETURNS SETOF restaurants AS $$
BEGIN
    RETURN QUERY
    SELECT *
    FROM restaurants
    WHERE user_id = auth.uid()
      AND to_tsvector('english', 
            coalesce(name, '') || ' ' || 
            coalesce(editorial_notes, '') || ' ' || 
            coalesce(array_to_string(tags, ' '), '')
          ) @@ plainto_tsquery('english', query)
    ORDER BY date_saved DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

**StoreKit 2 API (Apple):**

| Operation | API | Notes |
|-----------|-----|-------|
| **Load products** | `Product.products(for: [String])` | Async, returns `[Product]` |
| **Purchase** | `product.purchase()` | Returns `Product.PurchaseResult` |
| **Check entitlements** | `Transaction.currentEntitlements` | AsyncSequence, filters by `productType == .autoRenewable` |
| **Restore purchases** | Automatic via `Transaction.currentEntitlements` | No explicit restore call needed |

### Sync Flow (Background Task)

```
SyncService.syncNow()
    ↓
1. Fetch all local restaurants with needsSync=true from SwiftData
    ↓
2. For each local change:
    - POST/PATCH/DELETE to Supabase
    - On success: mark needsSync=false, update lastSyncedAt
    ↓
3. Fetch all restaurants from Supabase (GET /restaurants?user_id=eq.{uid})
    ↓
4. Compare server vs local (by updated_at timestamp)
    ↓
5. For each server change newer than local:
    - Update SwiftData record
    ↓
6. Subscribe to Supabase Realtime for INSERT/UPDATE/DELETE events
    ↓
7. On Realtime event:
    - Update SwiftData immediately
    - Trigger UI refresh via @Observable
```

**Sync Trigger Points:**
- App launch (after auth)
- Pull-to-refresh in HomeView
- Background task every 30 seconds (if online)
- After user creates/edits/deletes a restaurant

### 5.6 Bulk Operations Implementation

**Service Layer:**

`BulkOperationsService.swift` orchestrates multi-select actions (status changes, deletions, tag additions).

```swift
import Foundation
import SwiftData

@Observable
final class BulkOperationsService {
    // Progress state
    var currentOperation: BulkOperation?
    var progress: BulkProgress?
    
    struct BulkProgress {
        var total: Int
        var completed: Int
        var failed: [UUID: Error]
        
        var percentComplete: Double {
            guard total > 0 else { return 0 }
            return Double(completed) / Double(total)
        }
    }
    
    enum BulkOperation {
        case statusChange(to: CoverageStatus)
        case delete
        case addTags([String])
        case removeTags([String])
    }
    
    private let store: RestaurantStore
    private let syncService: SyncService
    
    init(store: RestaurantStore = .shared, syncService: SyncService = .shared) {
        self.store = store
        self.syncService = syncService
    }
    
    // MARK: - Batch Operations
    
    /// Execute bulk status change. Sequential with rollback on critical failure.
    func changeStatus(
        _ restaurants: [Restaurant],
        to status: CoverageStatus
    ) async throws {
        currentOperation = .statusChange(to: status)
        progress = BulkProgress(total: restaurants.count, completed: 0, failed: [:])
        defer { currentOperation = nil; progress = nil }
        
        for restaurant in restaurants {
            do {
                try await store.updateStatus(restaurant, to: status)
                progress?.completed += 1
            } catch {
                progress?.failed[restaurant.id] = error
                // Continue on partial failure (don't rollback already-succeeded updates)
            }
        }
        
        // Trigger background sync for all changes
        await syncService.syncNow()
        
        if let failed = progress?.failed, !failed.isEmpty {
            throw BulkOperationError.partialFailure(failedIds: Array(failed.keys))
        }
    }
    
    /// Execute bulk deletion. Sequential with no rollback (deletions are final).
    func delete(_ restaurants: [Restaurant]) async throws {
        currentOperation = .delete
        progress = BulkProgress(total: restaurants.count, completed: 0, failed: [:])
        defer { currentOperation = nil; progress = nil }
        
        for restaurant in restaurants {
            do {
                try await store.delete(restaurant)
                progress?.completed += 1
            } catch {
                progress?.failed[restaurant.id] = error
            }
        }
        
        await syncService.syncNow()
        
        if let failed = progress?.failed, !failed.isEmpty {
            throw BulkOperationError.partialFailure(failedIds: Array(failed.keys))
        }
    }
    
    /// Add tags to multiple restaurants. Parallel execution (no state dependencies).
    func addTags(_ tags: [String], to restaurants: [Restaurant]) async throws {
        currentOperation = .addTags(tags)
        progress = BulkProgress(total: restaurants.count, completed: 0, failed: [:])
        defer { currentOperation = nil; progress = nil }
        
        await withTaskGroup(of: (UUID, Error?).self) { group in
            for restaurant in restaurants {
                group.addTask {
                    do {
                        try await self.store.addTags(tags, to: restaurant)
                        return (restaurant.id, nil)
                    } catch {
                        return (restaurant.id, error)
                    }
                }
            }
            
            for await (id, error) in group {
                progress?.completed += 1
                if let error {
                    progress?.failed[id] = error
                }
            }
        }
        
        await syncService.syncNow()
        
        if let failed = progress?.failed, !failed.isEmpty {
            throw BulkOperationError.partialFailure(failedIds: Array(failed.keys))
        }
    }
}

enum BulkOperationError: LocalizedError {
    case partialFailure(failedIds: [UUID])
    
    var errorDescription: String? {
        switch self {
        case .partialFailure(let ids):
            return "\(ids.count) operations failed. Some records were not updated."
        }
    }
}
```

**Multi-Select State Management:**

`SelectionManager` injected as `@Environment` service (shared across HomeView + filtered views):

```swift
@Observable
final class SelectionManager {
    var selectedIds: Set<UUID> = []
    var isSelectionMode = false
    
    func toggleSelection(_ id: UUID) {
        if selectedIds.contains(id) {
            selectedIds.remove(id)
        } else {
            selectedIds.insert(id)
        }
    }
    
    func selectAll(_ restaurants: [Restaurant]) {
        selectedIds = Set(restaurants.map(\.id))
    }
    
    func clearSelection() {
        selectedIds.removeAll()
        isSelectionMode = false
    }
}

// In HomeView:
@Environment(SelectionManager.self) private var selectionManager
@State private var bulkService = BulkOperationsService()

var body: some View {
    List(vm.filteredRestaurants, selection: selectionManager.isSelectionMode ? $selectionManager.selectedIds : .constant([])) {
        RestaurantRow(restaurant: $0)
    }
    .toolbar {
        if selectionManager.isSelectionMode {
            BulkActionsToolbar(
                selectedCount: selectionManager.selectedIds.count,
                onDelete: {
                    let selected = vm.restaurants.filter { selectionManager.selectedIds.contains($0.id) }
                    try await bulkService.delete(selected)
                    selectionManager.clearSelection()
                },
                onStatusChange: { status in
                    let selected = vm.restaurants.filter { selectionManager.selectedIds.contains($0.id) }
                    try await bulkService.changeStatus(selected, to: status)
                    selectionManager.clearSelection()
                }
            )
        }
    }
}
```

**Error Handling (Partial Success UI):**

When `partialFailure` occurs, show alert with recovery options:

```swift
.alert("Bulk Operation Failed", isPresented: $showBulkError) {
    Button("View Failed Records") {
        // Navigate to filtered view showing only failed IDs
    }
    Button("Retry Failed") {
        // Re-attempt only failed operations
    }
    Button("OK") { }
} message: {
    Text("\(failedCount) of \(totalCount) operations failed. Successfully updated \(successCount) records.")
}
```

**Progress UI:**

- **1-10 records:** Spinner overlay (no progress bar — too fast to matter)
- **11-100 records:** Linear progress bar above list (updates every 5 records)
- **100+ records:** Full-screen modal with percentage + "Cancel" button

```swift
if let progress = bulkService.progress {
    BulkProgressView(
        operation: bulkService.currentOperation,
        progress: progress,
        onCancel: { bulkService.cancel() }
    )
}
```

---

### 5.7 Realtime Integration

**Subscription Initialization:**

`RealtimeService` subscribes to Supabase Realtime channels on app launch **after** successful auth. Owned by `SyncService` (not View layer).

```swift
import Foundation
import Supabase
import SwiftData

@Observable
final class RealtimeService {
    private let supabase = SupabaseClient(
        supabaseURL: Config.supabaseURL,
        supabaseKey: Config.supabaseAnonKey
    )
    
    private var channel: RealtimeChannel?
    var connectionState: ConnectionState = .disconnected
    
    enum ConnectionState {
        case disconnected
        case connecting
        case connected
        case error(Error)
    }
    
    // MARK: - Lifecycle
    
    /// Called by SyncService after auth completes
    func connect(userId: UUID) async {
        guard channel == nil else { return } // Already connected
        
        connectionState = .connecting
        
        channel = await supabase.realtime.channel("restaurants:\(userId)")
        
        // Subscribe to INSERT events
        await channel?.onInsert { [weak self] message in
            await self?.handleInsert(message)
        }
        
        // Subscribe to UPDATE events
        await channel?.onUpdate { [weak self] message in
            await self?.handleUpdate(message)
        }
        
        // Subscribe to DELETE events
        await channel?.onDelete { [weak self] message in
            await self?.handleDelete(message)
        }
        
        do {
            try await channel?.subscribe()
            connectionState = .connected
        } catch {
            connectionState = .error(error)
            // Retry after 5 seconds
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            await connect(userId: userId)
        }
    }
    
    func disconnect() async {
        await channel?.unsubscribe()
        channel = nil
        connectionState = .disconnected
    }
    
    // MARK: - Event Handlers
    
    private func handleInsert(_ message: RealtimeMessage) async {
        guard let restaurant = try? message.decodeRecord(as: SupabaseRestaurant.self) else { return }
        
        // Check for deduplication (if local record already exists with same updated_at)
        let context = ModelContext(/* access via SyncService */)
        let descriptor = FetchDescriptor<Restaurant>(predicate: #Predicate { $0.id == restaurant.id })
        
        guard let existing = try? context.fetch(descriptor).first else {
            // New record from another device → insert locally
            let local = restaurant.toSwiftData()
            context.insert(local)
            try? context.save()
            return
        }
        
        // Deduplication: if timestamps match, skip (already synced)
        if existing.updatedAt == restaurant.updatedAt {
            return
        }
        
        // Last-write-wins: server timestamp is newer → update local
        if restaurant.updatedAt > existing.updatedAt {
            existing.applyChanges(from: restaurant)
            existing.lastSyncedAt = Date()
            existing.needsSync = false
            try? context.save()
        }
    }
    
    private func handleUpdate(_ message: RealtimeMessage) async {
        guard let restaurant = try? message.decodeRecord(as: SupabaseRestaurant.self) else { return }
        
        let context = ModelContext(/* access via SyncService */)
        let descriptor = FetchDescriptor<Restaurant>(predicate: #Predicate { $0.id == restaurant.id })
        
        guard let existing = try? context.fetch(descriptor).first else { return }
        
        // Conflict resolution: last-write-wins
        if restaurant.updatedAt > existing.updatedAt {
            existing.applyChanges(from: restaurant)
            existing.lastSyncedAt = Date()
            existing.needsSync = false
            try? context.save()
        }
        
        // If local edit is newer, ignore server event (local change will sync via SyncService)
    }
    
    private func handleDelete(_ message: RealtimeMessage) async {
        guard let id = message.recordId else { return }
        
        let context = ModelContext(/* access via SyncService */)
        let descriptor = FetchDescriptor<Restaurant>(predicate: #Predicate { $0.id == id })
        
        if let existing = try? context.fetch(descriptor).first {
            context.delete(existing)
            try? context.save()
        }
    }
}

// Integration in SyncService:
@Observable
final class SyncService {
    private let realtimeService = RealtimeService()
    
    func startRealtimeSync(userId: UUID) async {
        await realtimeService.connect(userId: userId)
    }
    
    func stopRealtimeSync() async {
        await realtimeService.disconnect()
    }
}
```

**Event → SwiftData → UI Refresh Flow:**

```
Supabase Realtime Event (INSERT/UPDATE/DELETE)
    ↓
RealtimeService.handleInsert/Update/Delete
    ↓
SwiftData ModelContext (fetch existing record by ID)
    ↓
Conflict Resolution:
    - If server updated_at > local updated_at → apply server changes
    - If local updated_at > server updated_at → ignore event (local pending sync)
    - If timestamps equal → skip (already synced)
    ↓
context.save() → triggers SwiftData change notification
    ↓
@Query in HomeView auto-refreshes (SwiftUI observes @Query changes)
    ↓
UI re-renders with new data
```

**Connection Lifecycle:**

| Event | Action |
|-------|--------|
| **App Launch** | No connection (wait for auth) |
| **Auth Success** | `SyncService.startRealtimeSync(userId)` |
| **Network Drop** | `connectionState = .error`, auto-retry after 5s |
| **Manual Retry** | User taps "Reconnect" in SettingsView → calls `realtimeService.connect(userId)` |
| **Sign Out** | `SyncService.stopRealtimeSync()` → unsubscribe channel |
| **App Background** | Keep connection alive (Supabase handles reconnect on foreground) |

**Event Deduplication:**

Last-write-wins enforced via `updated_at` timestamp comparison:

```swift
// Example: User edits locally at 10:00:01, Realtime event arrives at 10:00:02 with server timestamp 10:00:00
if restaurant.updatedAt (10:00:00) > existing.updatedAt (10:00:01) {
    // Server is newer → apply changes
} else {
    // Local is newer → ignore event, local change will sync via SyncService
}
```

**Edge Case:** User edits locally while offline, reconnects, receives Realtime event for same record (another device edited it). Resolution:
- Local change has `needsSync = true` → `SyncService` pushes to server
- Server responds with conflict (409) → fetch latest, merge if needed (or last-write-wins)
- Supabase RLS + `updated_at` trigger ensures server always has authoritative timestamp

---

### 5.8 Export Service Interface

**Protocol Definition:**

```swift
import Foundation

protocol ExportService {
    /// Export restaurants to Markdown format
    /// - Parameters:
    ///   - restaurants: Filtered list of restaurants to export
    ///   - fields: User-selected fields to include (default: all)
    /// - Returns: Markdown-formatted string
    func exportMarkdown(
        _ restaurants: [Restaurant],
        fields: Set<ExportField>
    ) async throws -> String
    
    /// Export restaurants to CSV format
    /// - Parameters:
    ///   - restaurants: Filtered list of restaurants to export
    ///   - fields: User-selected fields to include (default: all)
    /// - Returns: CSV-formatted string (RFC 4180 compliant)
    func exportCSV(
        _ restaurants: [Restaurant],
        fields: Set<ExportField>
    ) async throws -> String
    
    /// Export restaurants to PDF format
    /// - Parameters:
    ///   - restaurants: Filtered list of restaurants to export
    ///   - fields: User-selected fields to include (default: all)
    /// - Returns: PDF data (ready for UIActivityViewController)
    func exportPDF(
        _ restaurants: [Restaurant],
        fields: Set<ExportField>
    ) async throws -> Data
}

enum ExportField: String, CaseIterable {
    case name
    case cuisineTypes = "cuisine_types"
    case neighborhood
    case city
    case coverageStatus = "coverage_status"
    case sourceType = "source_type"
    case sourceDetail = "source_detail"
    case editorialNotes = "editorial_notes"
    case tags
    case dateSaved = "date_saved"
    
    var displayName: String {
        switch self {
        case .name: return "Name"
        case .cuisineTypes: return "Cuisine Types"
        case .neighborhood: return "Neighborhood"
        case .city: return "City"
        case .coverageStatus: return "Coverage Status"
        case .sourceType: return "Source Type"
        case .sourceDetail: return "Source Detail"
        case .editorialNotes: return "Editorial Notes"
        case .tags: return "Tags"
        case .dateSaved: return "Date Saved"
        }
    }
}
```

**Implementation:**

```swift
import Foundation
import PDFKit

final class ExportServiceImpl: ExportService {
    
    // MARK: - Markdown Export
    
    func exportMarkdown(
        _ restaurants: [Restaurant],
        fields: Set<ExportField>
    ) async throws -> String {
        var output = "# Cularis Restaurant Export\n\n"
        output += "**Exported:** \(Date().formatted(date: .long, time: .shortened))\n"
        output += "**Total Records:** \(restaurants.count)\n\n"
        output += "---\n\n"
        
        for restaurant in restaurants {
            output += "## \(restaurant.name)\n\n"
            
            if fields.contains(.city) {
                output += "**City:** \(restaurant.city)\n"
            }
            if fields.contains(.neighborhood), let neighborhood = restaurant.neighborhood {
                output += "**Neighborhood:** \(neighborhood)\n"
            }
            if fields.contains(.cuisineTypes), !restaurant.cuisineTypes.isEmpty {
                output += "**Cuisine:** \(restaurant.cuisineTypes.joined(separator: ", "))\n"
            }
            if fields.contains(.coverageStatus) {
                output += "**Status:** \(restaurant.coverageStatus.rawValue)\n"
            }
            if fields.contains(.sourceType), let source = restaurant.sourceType {
                output += "**Source:** \(source.rawValue)"
                if fields.contains(.sourceDetail), let detail = restaurant.sourceDetail {
                    output += " (\(detail))"
                }
                output += "\n"
            }
            if fields.contains(.tags), !restaurant.tags.isEmpty {
                output += "**Tags:** \(restaurant.tags.map { "#\($0)" }.joined(separator: " "))\n"
            }
            if fields.contains(.editorialNotes), let notes = restaurant.editorialNotes {
                output += "\n\(notes)\n"
            }
            if fields.contains(.dateSaved) {
                output += "\n*Saved: \(restaurant.dateSaved.formatted(date: .abbreviated, time: .omitted))*\n"
            }
            
            output += "\n---\n\n"
        }
        
        return output
    }
    
    // MARK: - CSV Export
    
    func exportCSV(
        _ restaurants: [Restaurant],
        fields: Set<ExportField>
    ) async throws -> String {
        var rows: [[String]] = []
        
        // Header row
        var headers: [String] = []
        if fields.contains(.name) { headers.append("Name") }
        if fields.contains(.city) { headers.append("City") }
        if fields.contains(.neighborhood) { headers.append("Neighborhood") }
        if fields.contains(.cuisineTypes) { headers.append("Cuisine Types") }
        if fields.contains(.coverageStatus) { headers.append("Coverage Status") }
        if fields.contains(.sourceType) { headers.append("Source Type") }
        if fields.contains(.sourceDetail) { headers.append("Source Detail") }
        if fields.contains(.tags) { headers.append("Tags") }
        if fields.contains(.editorialNotes) { headers.append("Editorial Notes") }
        if fields.contains(.dateSaved) { headers.append("Date Saved") }
        rows.append(headers)
        
        // Data rows
        for restaurant in restaurants {
            var row: [String] = []
            if fields.contains(.name) { row.append(restaurant.name) }
            if fields.contains(.city) { row.append(restaurant.city) }
            if fields.contains(.neighborhood) { row.append(restaurant.neighborhood ?? "") }
            if fields.contains(.cuisineTypes) {
                // Pipe-separated for array values (not JSON — simpler for Excel/Sheets)
                row.append(restaurant.cuisineTypes.joined(separator: " | "))
            }
            if fields.contains(.coverageStatus) { row.append(restaurant.coverageStatus.rawValue) }
            if fields.contains(.sourceType) { row.append(restaurant.sourceType?.rawValue ?? "") }
            if fields.contains(.sourceDetail) { row.append(restaurant.sourceDetail ?? "") }
            if fields.contains(.tags) {
                row.append(restaurant.tags.joined(separator: " | "))
            }
            if fields.contains(.editorialNotes) { row.append(restaurant.editorialNotes ?? "") }
            if fields.contains(.dateSaved) {
                row.append(restaurant.dateSaved.formatted(date: .abbreviated, time: .omitted))
            }
            rows.append(row)
        }
        
        // Convert to RFC 4180 CSV (escape quotes, wrap fields with commas/newlines)
        return rows.map { row in
            row.map { field in
                if field.contains(",") || field.contains("\"") || field.contains("\n") {
                    return "\"\(field.replacingOccurrences(of: "\"", with: "\"\""))\""
                }
                return field
            }.joined(separator: ",")
        }.joined(separator: "\n")
    }
    
    // MARK: - PDF Export
    
    func exportPDF(
        _ restaurants: [Restaurant],
        fields: Set<ExportField>
    ) async throws -> Data {
        // PDF rendering must happen on main thread (PDFKit requirement)
        return await MainActor.run {
            let pdfMetaData = [
                kCGPDFContextCreator: "Cularis",
                kCGPDFContextTitle: "Restaurant Export"
            ]
            let format = UIGraphicsPDFRendererFormat()
            format.documentInfo = pdfMetaData as [String: Any]
            
            // A4 page size (595 x 842 points)
            let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842)
            let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
            
            let data = renderer.pdfData { context in
                var yOffset: CGFloat = 50
                let margin: CGFloat = 50
                let contentWidth = pageRect.width - (margin * 2)
                
                for (index, restaurant) in restaurants.enumerated() {
                    // Start new page if yOffset exceeds page height
                    if index > 0 && yOffset > pageRect.height - 100 {
                        context.beginPage()
                        yOffset = 50
                    }
                    
                    // Restaurant name (bold, 18pt)
                    let nameFont = UIFont.boldSystemFont(ofSize: 18)
                    let nameRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 30)
                    restaurant.name.draw(in: nameRect, withAttributes: [
                        .font: nameFont
                    ])
                    yOffset += 35
                    
                    // Fields (regular, 12pt)
                    let bodyFont = UIFont.systemFont(ofSize: 12)
                    let bodyAttributes: [NSAttributedString.Key: Any] = [.font: bodyFont]
                    
                    if fields.contains(.city) {
                        let text = "City: \(restaurant.city)"
                        let textRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 20)
                        text.draw(in: textRect, withAttributes: bodyAttributes)
                        yOffset += 20
                    }
                    
                    if fields.contains(.cuisineTypes), !restaurant.cuisineTypes.isEmpty {
                        let text = "Cuisine: \(restaurant.cuisineTypes.joined(separator: ", "))"
                        let textRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 20)
                        text.draw(in: textRect, withAttributes: bodyAttributes)
                        yOffset += 20
                    }
                    
                    // Editorial notes (wrap text if long)
                    if fields.contains(.editorialNotes), let notes = restaurant.editorialNotes {
                        let notesText = NSAttributedString(string: notes, attributes: bodyAttributes)
                        let notesSize = notesText.boundingRect(
                            with: CGSize(width: contentWidth, height: .greatestFiniteMagnitude),
                            options: [.usesLineFragmentOrigin],
                            context: nil
                        )
                        let notesRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: notesSize.height)
                        notesText.draw(in: notesRect)
                        yOffset += notesSize.height + 10
                    }
                    
                    // Separator line
                    yOffset += 10
                    let lineY = yOffset
                    context.cgContext.setStrokeColor(UIColor.gray.cgColor)
                    context.cgContext.setLineWidth(0.5)
                    context.cgContext.move(to: CGPoint(x: margin, y: lineY))
                    context.cgContext.addLine(to: CGPoint(x: pageRect.width - margin, y: lineY))
                    context.cgContext.strokePath()
                    yOffset += 20
                }
            }
            
            return data
        }
    }
}
```

**Error Handling (Large Exports):**

For 500+ records, export may exceed memory limits or timeout:

```swift
enum ExportError: LocalizedError {
    case tooManyRecords(count: Int, limit: Int)
    case pdfRenderingFailed(underlyingError: Error)
    case insufficientMemory
    
    var errorDescription: String? {
        switch self {
        case .tooManyRecords(let count, let limit):
            return "Cannot export \(count) records. Maximum is \(limit). Please apply filters to reduce record count."
        case .pdfRenderingFailed:
            return "PDF generation failed. Try exporting to Markdown or CSV instead."
        case .insufficientMemory:
            return "Not enough memory to complete export. Close other apps and try again."
        }
    }
}

// In ExportServiceImpl:
func exportPDF(_ restaurants: [Restaurant], fields: Set<ExportField>) async throws -> Data {
    // Enforce limit for PDF (memory-intensive)
    guard restaurants.count <= 1000 else {
        throw ExportError.tooManyRecords(count: restaurants.count, limit: 1000)
    }
    
    // Wrap in do-catch for memory pressure
    do {
        return try await /* rendering logic */
    } catch {
        throw ExportError.pdfRenderingFailed(underlyingError: error)
    }
}
```

**CSV Escaping:**

- Commas in restaurant names → wrapped in quotes: `"Le Bernardin, NYC"`
- Quotes in editorial notes → escaped with double quotes: `"She said ""amazing"""`
- Tags array → pipe-separated (not JSON): `michelin | fine-dining | seafood`

**Integration with ExportViewModel:**

```swift
@Observable
final class ExportViewModel {
    private let exportService: ExportService = ExportServiceImpl()
    private let paywallService: PaywallService
    
    var selectedFormat: ExportFormat = .markdown
    var selectedFields: Set<ExportField> = Set(ExportField.allCases)
    var isExporting = false
    var exportError: Error?
    
    func export(_ restaurants: [Restaurant]) async {
        // Gate check: Pro subscription required
        guard await paywallService.hasPro else {
            exportError = PaywallError.proRequired
            return
        }
        
        isExporting = true
        defer { isExporting = false }
        
        do {
            let data: Any
            switch selectedFormat {
            case .markdown:
                data = try await exportService.exportMarkdown(restaurants, fields: selectedFields)
            case .csv:
                data = try await exportService.exportCSV(restaurants, fields: selectedFields)
            case .pdf:
                data = try await exportService.exportPDF(restaurants, fields: selectedFields)
            }
            
            // Share via UIActivityViewController
            await presentShareSheet(data: data, format: selectedFormat)
        } catch {
            exportError = error
        }
    }
}
```

---

## 6. Security & Performance

### Security

**Authentication:**
- Supabase Auth with email + Apple Sign In
- Auth tokens stored in Keychain (native — no third-party wrapper)
- Tokens auto-refreshed by `supabase-swift` SDK
- RLS policies enforce `auth.uid() = user_id` on all restaurant operations

**Data Protection:**
- All network calls via HTTPS (ATS — App Transport Security enabled)
- No sensitive data in UserDefaults (only preferences)
- Auth tokens in Keychain with `kSecAttrAccessible` = `.whenUnlocked`
- No API keys hardcoded — injected via `.xcconfig` files (excluded from git)

**Subscription Validation:**
- StoreKit 2 `Transaction.currentEntitlements` validates server-side with Apple
- No client-side bypass possible (server-signed receipts)
- Free tier gate enforced client-side (50 records), but export gate relies on StoreKit entitlement check

**RLS Policies:**
- Users can only read/write their own restaurant records
- No cross-user data leakage
- Supabase RLS enforced at database layer (not client-side)

### Performance

**Launch Time:**
- Target: < 2 seconds to interactive on iPhone 14+
- Strategy:
  - Load restaurants from SwiftData (local cache) first → instant UI
  - Background sync with Supabase after UI appears
  - No blocking network calls on launch

**List Scrolling:**
- Target: 60fps with 1,000+ records
- Strategy:
  - `List` with SwiftUI (lazy rendering)
  - No images in list rows (text + badges only)
  - Virtual scrolling (SwiftUI handles recycling)

**Search Performance:**
- Target: < 200ms response time for search results
- Strategy:
  - Supabase full-text search (GIN index on `restaurants`)
  - Debounced search input (300ms delay after typing stops)
  - Local filtering for active filters (no round-trip to Supabase)

**Sync Performance:**
- Background sync every 30 seconds (non-blocking)
- Batch operations: sync all pending changes in one request
- Optimistic UI updates (write to SwiftData immediately, sync to Supabase in background)

**Export Performance:**
- Target: < 2 seconds to generate export for 500 records
- Strategy:
  - Markdown/CSV: string concatenation (fast)
  - PDF: `PDFKit` rendering in background thread
  - Export respects current filter state (no need to export full dataset)

### Memory Management

- ViewModels deallocate with Views (no retain cycles)
- SwiftData queries use `@Query` with predicates (no loading entire dataset)
- Large exports generated on background thread, shared via iOS share sheet (no in-memory storage)

---

## 7. Setup & Deployment

### Development Setup (CLI-First)

**Prerequisites:**
```bash
# Install Xcode 16+
xcode-select --install

# Install Homebrew dependencies
brew install xcodegen swiftlint

# Install Supabase CLI (for local dev + migrations)
brew install supabase/tap/supabase
```

**Project Setup:**
```bash
cd Cularis/

# Generate Xcode project from project.yml
xcodegen generate

# Install SPM dependencies (automatic on first build)
# Supabase Swift SDK: https://github.com/supabase/supabase-swift

# Open in Xcode
open Cularis.xcodeproj
```

**Supabase Backend Setup:**
```bash
# Create Supabase project (do once, manual or via CLI)
supabase projects create cularis --org-id <your-org-id>

# Link local project to remote
supabase link --project-ref <project-ref>

# Apply database migrations
supabase db push

# Get Supabase URL and anon key
supabase status
# → API URL: https://<project-ref>.supabase.co
# → anon key: <public-anon-key>
```

**Environment Configuration:**

Create `Cularis/Config.xcconfig` (excluded from git):
```
SUPABASE_URL = https://<project-ref>.supabase.co
SUPABASE_ANON_KEY = <public-anon-key>
```

Update `Info.plist`:
```xml
<key>SUPABASE_URL</key>
<string>$(SUPABASE_URL)</string>
<key>SUPABASE_ANON_KEY</key>
<string>$(SUPABASE_ANON_KEY)</string>
```

Load in `Config.swift`:
```swift
enum Config {
    static let supabaseURL = URL(string: Bundle.main.infoDictionary?["SUPABASE_URL"] as! String)!
    static let supabaseAnonKey = Bundle.main.infoDictionary?["SUPABASE_ANON_KEY"] as! String
}
```

### App Store Connect Setup

**1. Create App Record:**
```bash
# Via ASC CLI (if available) or manual via App Store Connect web
# App Name: Cularis
# Bundle ID: com.kellyclaudeai.cularis
# Primary Language: English (U.S.)
# SKU: cularis-ios-2026
```

**2. Create Subscription Group:**
- Subscription Group Name: `cularis-subscriptions`
- Subscription Group Reference Name: `cularis_subscriptions`

**3. Create Subscription Products:**
```
Product ID: com.kellyclaudeai.cularis.weekly
Price: $7.99/week
Free Trial: 7 days (optional)

Product ID: com.kellyclaudeai.cularis.monthly
Price: $19.99/month
Free Trial: 7 days (optional)

Product ID: com.kellyclaudeai.cularis.annual
Price: $149/year (hero tier, "Best Value" badge)
Free Trial: 7 days (optional)
```

**4. Configure App Privacy:**
- Privacy Policy URL: `https://cularis.com/privacy`
- Terms of Use URL: `https://cularis.com/terms`

### Testing (Phase 3)

**Unit Tests:**
```bash
xcodebuild test \
  -project Cularis.xcodeproj \
  -scheme Cularis \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=18.0' \
  -only-testing:CularisTests
```

**UI Tests:**
```bash
xcodebuild test \
  -project Cularis.xcodeproj \
  -scheme Cularis \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=18.0' \
  -only-testing:CularisUITests
```

**Test Account:**
- Email: `kellyclaude.test@gmail.com`
- Password: Retrieved from macOS Keychain (`factory-test-credentials`)
- Auth: Both email+password AND Apple Sign In must be tested

### TestFlight Deployment

**Build & Upload:**
```bash
# Archive for release
xcodebuild archive \
  -project Cularis.xcodeproj \
  -scheme Cularis \
  -configuration Release \
  -archivePath ./build/Cularis.xcarchive

# Export IPA
xcodebuild -exportArchive \
  -archivePath ./build/Cularis.xcarchive \
  -exportPath ./build \
  -exportOptionsPlist ExportOptions.plist

# Upload to TestFlight (requires App Store Connect API key)
xcrun altool --upload-app \
  --type ios \
  --file ./build/Cularis.ipa \
  --apiKey <api-key-id> \
  --apiIssuer <issuer-id>
```

**Beta Testing:**
- Internal Testing: 10 testers (food writer community)
- External Testing: 100 testers (via TestFlight public link)
- Collect feedback via TestFlight feedback form

### App Store Submission

**Pre-Flight Checklist:**
- [ ] All 5 Phase 3 Test Gates passed (lint, build, flow tests, NFR assess, full suite)
- [ ] Privacy Policy + Terms of Use live at `cularis.com/privacy` and `cularis.com/terms`
- [ ] App Store screenshots uploaded (6.9" iPhone + 13" iPad)
- [ ] App Store description + keywords finalized
- [ ] Subscription products created in ASC
- [ ] Supabase RLS policies verified (no cross-user data leakage)
- [ ] StoreKit 2 entitlement check verified (no client-side bypass)

**Submit for Review:**
```bash
# Via ASC CLI (if available) or manual via App Store Connect web
# Select build → Add for Review → Answer questionnaires → Submit
```

---

## ADRs (Architectural Decision Records)

### ADR-001: Supabase Backend (Required by PRD)

**Decision:** Use Supabase for backend instead of local-only with CloudKit.

**Rationale:**
- PRD explicitly specifies: "Cloud Sync — Supabase backend for data storage, real-time sync across iPhone ↔ iPad, auth via Supabase (email + Apple Sign In)"
- Full-text search requirement (Postgres GIN index)
- Cross-platform auth (email + Apple Sign In) supported by Supabase Auth
- RLS policies enforce user data isolation at database layer

**Alternatives Considered:**
- **CloudKit:** iOS-native, free, but lacks full-text search and requires Apple-only auth
- **Local-only (SwiftData):** No sync, no cross-device support — does not meet PRD requirements

**Consequences:**
- Free tier supports 500+ users (Supabase: 500MB database, 2GB bandwidth/month)
- Additional complexity (Supabase account, migrations, RLS policies)
- Requires internet connection for sync (offline mode supported via local SwiftData cache)

---

### ADR-002: SwiftData for Local Cache (Not Primary Store)

**Decision:** Use SwiftData as local cache, Supabase as source of truth.

**Rationale:**
- PRD requires real-time sync across devices (Supabase Realtime)
- SwiftData provides offline mode + instant UI updates (optimistic writes)
- Conflict resolution: last-write-wins (server `updated_at` timestamp authoritative)

**Alternatives Considered:**
- **SwiftData only:** No cross-device sync, no full-text search
- **Core Data:** Legacy API, SwiftData is modern iOS 17+ replacement

**Consequences:**
- Dual data layer (SwiftData + Supabase) adds sync complexity
- Background sync task required (every 30s)
- Local cache must track `needsSync` flag for pending changes

---

### ADR-003: StoreKit 2 Native (No RevenueCat)

**Decision:** Use StoreKit 2 native async/await APIs for subscriptions.

**Rationale:**
- Factory default for iOS subscription apps
- Eliminates 1% RevenueCat fee ($149 ARR = $1.49 saved, but scales)
- StoreKit 2 async/await is clean, no callback hell
- `Transaction.currentEntitlements` validates server-side with Apple (no client bypass)

**Alternatives Considered:**
- **RevenueCat:** Adds 1% fee, overkill for single-platform app

**Consequences:**
- Must implement subscription UI manually (no RevenueCat paywall templates)
- Must handle StoreKit 2 purchase flow, restore purchases, entitlement checks
- No cross-platform subscription management (iOS-only app, not a concern)

---

### ADR-004: No Google Places API (Deferred to Post-MVP)

**Decision:** No Google Places API integration for restaurant autocomplete/geocoding in MVP.

**Rationale:**
- PRD lists Google Places API as "moderate cost, deferred to post-MVP if budget allows"
- MVP focuses on manual entry with all professional fields (name, cuisine, city, etc.)
- Target users (food writers) have accurate restaurant names from their sources (newsletters, press trips)

**Alternatives Considered:**
- **Google Places API:** Costs $17/1000 requests (autocomplete) + $5/1000 requests (details)
- **Apple MapKit:** Free, but lacks restaurant-specific data (cuisine, hours, etc.)

**Consequences:**
- Users manually enter restaurant name + city (no autocomplete)
- Post-MVP: add Google Places API if user feedback requests it

---

**End of Architecture Document**
