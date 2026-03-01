# Cularis — Supabase Setup Guide

This guide walks through setting up the Supabase backend for Cularis, including database schema, RLS policies, full-text search, and authentication.

## Prerequisites

- Supabase CLI installed: `brew install supabase/tap/supabase`
- A Supabase account (free tier is sufficient for development)

## Setup Steps

### 1. Create Supabase Project

#### Option A: Via Supabase Dashboard (Recommended)
1. Go to [https://app.supabase.com](https://app.supabase.com)
2. Click "New Project"
3. Enter project details:
   - **Name**: Cularis (or cularis-dev for development)
   - **Database Password**: Generate a strong password and save it securely
   - **Region**: Choose closest to your target users
   - **Pricing Plan**: Free (sufficient for development and early production)
4. Wait for project creation (~2 minutes)

#### Option B: Via Supabase CLI
```bash
# Create project (requires organization ID)
supabase projects create cularis --org-id <your-org-id> --plan free --region us-east-1

# Link local project to remote
cd /path/to/cularis
supabase link --project-ref <project-ref>
```

### 2. Configure Environment Variables

1. Copy the example environment file:
   ```bash
   cp .env.example .env.local
   ```

2. Get your Supabase credentials:
   - Go to your Supabase project dashboard
   - Navigate to **Settings > API**
   - Copy the following values:
     - **Project URL** (e.g., `https://abcdefgh.supabase.co`)
     - **Anon/Public Key** (starts with `eyJ...`)

3. Edit `.env.local` and replace placeholder values:
   ```bash
   SUPABASE_URL=https://your-actual-project-ref.supabase.co
   SUPABASE_ANON_KEY=eyJ...your-actual-anon-key
   SUPABASE_DB_URL=postgresql://postgres:[YOUR-PASSWORD]@db.your-project-ref.supabase.co:5432/postgres
   ```

   **Note:** The `SUPABASE_DB_URL` format is:
   - Go to **Settings > Database > Connection String > URI**
   - Replace `[YOUR-PASSWORD]` with your database password

### 3. Deploy Database Schema

The migration file `supabase/migrations/20260228000000_initial_schema.sql` contains:
- `restaurants` table with all PRD-specified fields
- RLS policies (users can only access their own data)
- Full-text search GIN index
- `search_restaurants()` function for efficient search
- Auto-update trigger for `updated_at` timestamp

#### Deploy Migration

**Option A: Via Supabase Dashboard (Manual)**
1. Go to **SQL Editor** in your Supabase dashboard
2. Open `supabase/migrations/20260228000000_initial_schema.sql`
3. Copy the entire SQL content
4. Paste into the SQL Editor and click **Run**

**Option B: Via Supabase CLI (Recommended for CI/CD)**
```bash
# Push migrations to remote database
supabase db push --db-url "$SUPABASE_DB_URL"

# Or if you've linked the project:
supabase db push
```

### 4. Verify Schema Deployment

Run the following SQL in the Supabase SQL Editor to verify:

```sql
-- Check table exists
SELECT * FROM information_schema.tables WHERE table_name = 'restaurants';

-- Check RLS is enabled
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'restaurants';

-- Check policies exist
SELECT policyname, cmd 
FROM pg_policies 
WHERE tablename = 'restaurants';

-- Check search function exists
SELECT proname, prosrc 
FROM pg_proc 
WHERE proname = 'search_restaurants';
```

Expected results:
- ✅ `restaurants` table exists
- ✅ `rowsecurity = true`
- ✅ 4 policies: SELECT, INSERT, UPDATE, DELETE
- ✅ `search_restaurants` function exists

### 5. Configure Authentication

#### Enable Email Authentication
1. Go to **Authentication > Providers**
2. Enable **Email** provider
3. Configure email templates (optional):
   - Go to **Authentication > Email Templates**
   - Customize "Confirm Signup", "Magic Link", "Reset Password" templates

#### Enable Apple Sign-In
1. Go to **Authentication > Providers**
2. Enable **Apple** provider
3. Configure Apple credentials:
   - **Service ID**: (from Apple Developer Portal)
   - **Client ID**: (from Apple Developer Portal)
   - **Team ID**: (from Apple Developer Portal)
   - **Key ID**: (from Apple Developer Portal)
   - **Private Key**: (from Apple Developer Portal .p8 file)

**Note:** Apple Sign-In setup requires:
- Apple Developer Program membership ($99/year)
- App ID configured in Apple Developer Portal
- Services ID configured with Sign in with Apple capability
- Private key generated for Sign in with Apple

Detailed guide: [Supabase Apple Sign-In Docs](https://supabase.com/docs/guides/auth/social-login/auth-apple)

### 6. Test Database Access

Create a test user and restaurant record:

```sql
-- Create test user (via Supabase Auth dashboard or SQL)
-- Go to Authentication > Users > Add User
-- Email: test@cularis.com
-- Password: TestPassword123!

-- Insert test restaurant (run as authenticated user)
INSERT INTO restaurants (
    user_id,
    name,
    city,
    cuisine_types,
    neighborhood,
    coverage_status,
    source_type,
    source_detail,
    editorial_notes,
    tags
) VALUES (
    (SELECT id FROM auth.users WHERE email = 'test@cularis.com'),
    'Le Bernardin',
    'New York',
    ARRAY['Seafood', 'Fine Dining', 'French'],
    'Midtown West',
    'want-to-visit',
    'newsletter',
    'Eater NY - Best Restaurants 2026',
    'Three Michelin stars. Chef Eric Ripert. Known for impeccable seafood preparations.',
    ARRAY['michelin', 'seafood', 'ripert', 'special-occasion']
);

-- Test full-text search
SELECT search_restaurants('michelin seafood');

-- Test RLS (should only return user's own records)
SELECT * FROM restaurants;
```

### 7. Local Development with Supabase

For local development with Supabase local instance:

```bash
# Start local Supabase (Docker required)
supabase start

# This will output:
# API URL: http://localhost:54321
# DB URL: postgresql://postgres:postgres@localhost:54322/postgres
# Studio URL: http://localhost:54323

# Apply migrations to local instance
supabase db reset

# Stop local instance
supabase stop
```

Update `.env.local` for local development:
```bash
# Local Supabase
SUPABASE_URL=http://localhost:54321
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### 8. iOS App Integration

The iOS app will load Supabase credentials from a `Config.swift` file:

```swift
// Services/Config.swift
import Foundation

enum Config {
    static let supabaseURL = URL(string: ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? "")!
    static let supabaseAnonKey = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] ?? ""
}
```

Credentials should be injected via Xcode scheme environment variables (from `.env.local`).

**Never hardcode credentials in Swift files checked into git.**

## Schema Reference

### `restaurants` Table

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | UUID | PK, default uuid_generate_v4() | Unique identifier |
| `user_id` | UUID | FK → auth.users(id), NOT NULL | Owner (RLS enforced) |
| `name` | TEXT | NOT NULL | Restaurant name |
| `cuisine_types` | TEXT[] | default '{}' | Array of cuisine types |
| `neighborhood` | TEXT | nullable | Neighborhood/district |
| `city` | TEXT | NOT NULL | City location |
| `coverage_status` | TEXT | CHECK constraint, default 'want-to-visit' | Workflow stage |
| `source_type` | TEXT | CHECK constraint, nullable | Attribution source type |
| `source_detail` | TEXT | nullable | Detailed attribution |
| `editorial_notes` | TEXT | nullable | Rich text notes |
| `tags` | TEXT[] | default '{}' | User-defined tags |
| `date_saved` | TIMESTAMPTZ | NOT NULL, default NOW() | When record was created |
| `created_at` | TIMESTAMPTZ | NOT NULL, default NOW() | Row creation timestamp |
| `updated_at` | TIMESTAMPTZ | NOT NULL, default NOW() | Auto-updated on change |

### Coverage Status Values
- `want-to-visit` — Saved for future visit
- `visited` — Visited but not yet reviewed
- `reviewed` — Reviewed, draft in progress
- `published` — Published review/article

### Source Type Values
- `friend` — Friend recommendation
- `newsletter` — From culinary newsletter
- `instagram` — Instagram post/story
- `tiktok` — TikTok video
- `press-trip` — Press trip or event
- `other` — Other source

### Indexes
- `idx_restaurants_user_id` — B-tree on `user_id` (for user-scoped queries)
- `idx_restaurants_date_saved` — B-tree DESC on `date_saved` (for chronological sorting)
- `idx_restaurants_coverage_status` — B-tree on `coverage_status` (for filtering)
- `idx_restaurants_search` — GIN on full-text search columns (for fast search)

### RLS Policies
All policies enforce: **`auth.uid() = user_id`**

- `Users can read own restaurants` (SELECT)
- `Users can insert own restaurants` (INSERT)
- `Users can update own restaurants` (UPDATE)
- `Users can delete own restaurants` (DELETE)

### Functions
- `search_restaurants(query TEXT)` — Full-text search with RLS enforcement
- `update_updated_at_column()` — Trigger function for auto-updating `updated_at`

## Troubleshooting

### Migration Fails with "relation already exists"
If you've run the migration multiple times:
```sql
-- Drop and recreate (WARNING: deletes all data)
DROP TABLE IF EXISTS restaurants CASCADE;
-- Then re-run the migration
```

### RLS Policies Block All Access
Check that you're authenticated:
```sql
-- Current user ID
SELECT auth.uid();

-- If NULL, you're not authenticated
-- Sign in via Supabase Auth before querying
```

### Full-Text Search Returns No Results
Check the search index:
```sql
-- Verify GIN index exists
SELECT indexname, indexdef 
FROM pg_indexes 
WHERE tablename = 'restaurants' AND indexname = 'idx_restaurants_search';

-- Test search directly
SELECT * FROM restaurants 
WHERE to_tsvector('english', name || ' ' || coalesce(editorial_notes, '')) 
      @@ plainto_tsquery('english', 'your-search-term');
```

### Apple Sign-In Configuration Issues
Ensure:
1. Apple Developer account is active
2. App ID has "Sign in with Apple" capability enabled
3. Services ID is configured and verified
4. Private key (.p8 file) is correctly pasted into Supabase
5. Redirect URL in Apple portal matches Supabase auth callback URL

## Security Best Practices

1. **Never commit `.env.local`** — It's gitignored by default
2. **Use anon key client-side** — RLS policies protect data access
3. **Keep service_role key secret** — Never expose in client apps
4. **Rotate keys periodically** — Use Supabase dashboard to regenerate
5. **Monitor Auth logs** — Check for suspicious login attempts
6. **Enable MFA for admin accounts** — Protect Supabase dashboard access

## Production Checklist

Before launching to production:
- [ ] Supabase project created with production database password
- [ ] Database schema deployed via migration
- [ ] RLS policies tested with multiple users
- [ ] Full-text search function tested with 500+ records
- [ ] Email auth templates customized with brand
- [ ] Apple Sign-In configured and tested
- [ ] Environment variables set in production environment
- [ ] Database backups enabled (Supabase Pro tier or manual exports)
- [ ] Monitoring alerts configured (Supabase dashboard)
- [ ] API rate limits reviewed (Supabase free tier: 500 requests/second)

## Support Resources

- **Supabase Docs:** [https://supabase.com/docs](https://supabase.com/docs)
- **Supabase Discord:** [https://discord.supabase.com](https://discord.supabase.com)
- **Architecture Doc:** `_bmad-output/planning-artifacts/architecture.md`
- **PRD:** `_bmad-output/planning-artifacts/prd.md`

---

**Setup Complete!** 🎉

Your Supabase backend is now ready for iOS integration. Next steps:
1. Initialize Xcode project with XcodeGen
2. Add `supabase-swift` dependency via SPM
3. Implement `RestaurantStore` service layer
4. Build authentication flow

See `architecture.md` for detailed iOS integration guidance.
