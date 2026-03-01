# Cularis — Professional Restaurant Knowledge Base

**Platform:** iOS 18.0+  
**Status:** Story 1.4 Complete — Supabase Client Configured ✅

---

## Overview

Cularis is a professional restaurant knowledge base for iOS — a dedicated research corpus for food writers, restaurant critics, culinary newsletter authors, and concierge staff who track hundreds of restaurants as a professional activity.

**Think:** Notion for restaurants, but purpose-built with domain-specific fields and professional export.

---

## Project Structure

```
cularis/
├── _bmad-output/                    # Planning artifacts (PRD, architecture, stories)
├── supabase/                        # Supabase backend configuration
│   ├── config.toml                  # Supabase CLI config
│   └── migrations/                  # Database migrations
│       └── 20260228000000_initial_schema.sql  # Complete schema with RLS
├── .env.example                     # Environment template (check into git)
├── .env.local                       # Your credentials (gitignored)
├── .gitignore                       # Git exclusions
├── SUPABASE_SETUP.md               # Complete Supabase setup guide
├── README.md                        # This file
└── intake.md                        # Original project intake
```

---

## Current Status: Story 1.4 Complete ✅

### ✅ Story 1.1: Supabase Schema — COMPLETE
- [x] Supabase CLI installed and initialized
- [x] Complete database schema created in `supabase/migrations/20260228000000_initial_schema.sql`
- [x] `restaurants` table with all PRD fields
- [x] RLS policies: users can only access their own restaurants
- [x] Full-text search function (`search_restaurants`) with GIN index
- [x] Environment config files (`.env.example`, `.env.local`)
- [x] Comprehensive setup documentation (`SUPABASE_SETUP.md`)

### ✅ Story 1.2: SwiftData Models — COMPLETE
- [x] `Restaurant` SwiftData model created
- [x] ModelContainer configured in `CularisApp.swift`
- [x] Local cache layer with sync metadata

### ✅ Story 1.4: Supabase Client Configuration — COMPLETE
- [x] iOS project structure created with XcodeGen
- [x] `supabase-swift` dependency added via SPM (v2.41.1)
- [x] `SupabaseService` singleton service implemented
- [x] Environment variable loading (`Config.swift` + `Info.plist`)
- [x] Auth state observer (listens for sign-in/sign-out events)
- [x] Session management (Keychain storage/restore)
- [x] Network error handling with exponential backoff retry (1s, 2s, 4s)
- [x] 15 unit tests (13 passing, 2 integration tests disabled)
- [x] Build verified: **BUILD SUCCEEDED** ✅

### ⏳ Next Steps
- [ ] Story 1.5: RestaurantStore Service (CRUD operations)
- [ ] Story 1.6: SyncService (background sync SwiftData ↔ Supabase)
- [ ] Story 1.7: Authentication UI (sign-in/sign-up screens)
- [ ] **Manual:** Create Supabase project and deploy schema
- [ ] **Manual:** Configure authentication (email + Apple Sign-In)

---

## Quick Start

### 1. Create Supabase Project

Follow the detailed guide in **[SUPABASE_SETUP.md](./SUPABASE_SETUP.md)** for complete instructions.

**Quick version:**
1. Go to [https://app.supabase.com](https://app.supabase.com)
2. Create new project (free tier)
3. Copy Project URL and Anon Key
4. Update `.env.local` with your credentials

### 2. Deploy Database Schema

**Option A: Via Supabase Dashboard**
1. Open **SQL Editor** in your Supabase project
2. Copy contents of `supabase/migrations/20260228000000_initial_schema.sql`
3. Paste and click **Run**

**Option B: Via Supabase CLI**
```bash
# Link project (replace <project-ref> with your project ID)
supabase link --project-ref <project-ref>

# Push migrations
supabase db push
```

### 3. Verify Setup

Run this SQL in the Supabase SQL Editor:
```sql
-- Check table exists
SELECT * FROM information_schema.tables WHERE table_name = 'restaurants';

-- Check RLS is enabled
SELECT tablename, rowsecurity FROM pg_tables WHERE tablename = 'restaurants';

-- Check policies exist (should return 4 rows)
SELECT policyname FROM pg_policies WHERE tablename = 'restaurants';
```

### 4. Configure Authentication

1. Go to **Authentication > Providers**
2. Enable **Email** provider
3. Enable **Apple** provider (requires Apple Developer setup)

See `SUPABASE_SETUP.md` § 5 for detailed Apple Sign-In configuration.

---

## Database Schema

### `restaurants` Table

Complete table with all PRD-specified fields:

```sql
CREATE TABLE restaurants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    cuisine_types TEXT[] DEFAULT '{}',
    neighborhood TEXT,
    city TEXT NOT NULL,
    coverage_status TEXT NOT NULL DEFAULT 'want-to-visit',
    source_type TEXT,
    source_detail TEXT,
    editorial_notes TEXT,
    tags TEXT[] DEFAULT '{}',
    date_saved TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

### Security: Row-Level Security (RLS)

All policies enforce: **`auth.uid() = user_id`**

Users can only read, insert, update, and delete their own restaurant records. Cross-user data leakage is prevented at the database layer.

### Full-Text Search

GIN index on combined text fields for fast search:
```sql
CREATE INDEX idx_restaurants_search ON restaurants USING gin(
    to_tsvector('english', 
        coalesce(name, '') || ' ' || 
        coalesce(editorial_notes, '') || ' ' || 
        coalesce(array_to_string(tags, ' '), '')
    )
);
```

Search function with RLS enforcement:
```sql
SELECT * FROM search_restaurants('michelin seafood');
```

---

## Tech Stack

- **Platform:** iOS 18.0+
- **Language:** Swift 6.0
- **Framework:** SwiftUI + MVVM (`@Observable`)
- **Backend:** Supabase (Postgres + Auth + Realtime)
- **Payments:** StoreKit 2 (native)
- **Project Generator:** XcodeGen
- **Linting:** SwiftLint

See `_bmad-output/planning-artifacts/architecture.md` for full technical details.

---

## Monetization

**Subscription Model:**
- **Free Tier:** Up to 50 restaurants (full features, no export)
- **Pro Tier:** Unlimited restaurants + export (Markdown, CSV, PDF) + bulk operations
  - Annual: **$149/yr** (hero tier, "Best Value")
  - Monthly: **$19.99/mo**
  - Weekly: **$7.99/wk**

Target market: Professional food writers, critics, newsletter authors (~5,000 TAM in US).

---

## Documentation

- **[SUPABASE_SETUP.md](./SUPABASE_SETUP.md)** — Complete backend setup guide
- **[_bmad-output/planning-artifacts/prd.md](./_bmad-output/planning-artifacts/prd.md)** — Product Requirements Document
- **[_bmad-output/planning-artifacts/architecture.md](./_bmad-output/planning-artifacts/architecture.md)** — Technical Architecture

---

## Story Progress

### ✅ Story 1.1: Supabase Project Setup & Schema Migration (COMPLETE)
- Supabase initialized
- Complete schema with RLS policies
- Full-text search function
- Environment config
- Setup documentation

### 🔜 Story 1.2: SwiftData Models (Next)
- Create `Restaurant` SwiftData model
- Local cache layer
- Sync metadata fields

---

## Support

For questions or issues:
- **Supabase Docs:** [https://supabase.com/docs](https://supabase.com/docs)
- **Architecture Reference:** `_bmad-output/planning-artifacts/architecture.md`
- **PRD Reference:** `_bmad-output/planning-artifacts/prd.md`

---

**Status:** Foundation complete, ready for iOS app development 🚀
