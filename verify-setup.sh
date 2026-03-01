#!/bin/bash
# Cularis Setup Verification Script
# Checks that Story 1.1 deliverables are complete

set -e

echo "🔍 Verifying Cularis Supabase Setup (Story 1.1)..."
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check functions
check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $1 exists"
        return 0
    else
        echo -e "${RED}✗${NC} $1 missing"
        return 1
    fi
}

check_dir() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $1/ directory exists"
        return 0
    else
        echo -e "${RED}✗${NC} $1/ directory missing"
        return 1
    fi
}

check_command() {
    if command -v "$1" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 installed"
        return 0
    else
        echo -e "${RED}✗${NC} $1 not found"
        return 1
    fi
}

FAILURES=0

echo "📋 Checking Required Files..."
check_file ".gitignore" || ((FAILURES++))
check_file ".env.example" || ((FAILURES++))
check_file ".env.local" || ((FAILURES++))
check_file "README.md" || ((FAILURES++))
check_file "SUPABASE_SETUP.md" || ((FAILURES++))
check_file "supabase/config.toml" || ((FAILURES++))
check_file "supabase/migrations/20260228000000_initial_schema.sql" || ((FAILURES++))
echo ""

echo "📁 Checking Directory Structure..."
check_dir "supabase" || ((FAILURES++))
check_dir "supabase/migrations" || ((FAILURES++))
check_dir "_bmad-output/planning-artifacts" || ((FAILURES++))
echo ""

echo "🛠️  Checking Required Tools..."
check_command "supabase" || ((FAILURES++))
echo ""

echo "🔎 Checking Migration File Contents..."
if grep -q "CREATE TABLE restaurants" supabase/migrations/20260228000000_initial_schema.sql; then
    echo -e "${GREEN}✓${NC} restaurants table definition found"
else
    echo -e "${RED}✗${NC} restaurants table definition missing"
    ((FAILURES++))
fi

if grep -q "ENABLE ROW LEVEL SECURITY" supabase/migrations/20260228000000_initial_schema.sql; then
    echo -e "${GREEN}✓${NC} RLS enabled"
else
    echo -e "${RED}✗${NC} RLS not enabled"
    ((FAILURES++))
fi

if grep -q "search_restaurants" supabase/migrations/20260228000000_initial_schema.sql; then
    echo -e "${GREEN}✓${NC} Full-text search function defined"
else
    echo -e "${RED}✗${NC} Full-text search function missing"
    ((FAILURES++))
fi

if grep -q "idx_restaurants_search" supabase/migrations/20260228000000_initial_schema.sql; then
    echo -e "${GREEN}✓${NC} GIN search index defined"
else
    echo -e "${RED}✗${NC} GIN search index missing"
    ((FAILURES++))
fi

RLS_POLICIES=("Users can read own restaurants" "Users can insert own restaurants" "Users can update own restaurants" "Users can delete own restaurants")
for policy in "${RLS_POLICIES[@]}"; do
    if grep -q "$policy" supabase/migrations/20260228000000_initial_schema.sql; then
        echo -e "${GREEN}✓${NC} RLS policy: $policy"
    else
        echo -e "${RED}✗${NC} RLS policy missing: $policy"
        ((FAILURES++))
    fi
done
echo ""

echo "⚙️  Checking Environment Configuration..."
if grep -q "SUPABASE_URL" .env.example; then
    echo -e "${GREEN}✓${NC} .env.example has SUPABASE_URL"
else
    echo -e "${RED}✗${NC} .env.example missing SUPABASE_URL"
    ((FAILURES++))
fi

if grep -q "SUPABASE_ANON_KEY" .env.example; then
    echo -e "${GREEN}✓${NC} .env.example has SUPABASE_ANON_KEY"
else
    echo -e "${RED}✗${NC} .env.example missing SUPABASE_ANON_KEY"
    ((FAILURES++))
fi

if grep -q ".env.local" .gitignore; then
    echo -e "${GREEN}✓${NC} .env.local is gitignored"
else
    echo -e "${YELLOW}⚠${NC}  .env.local not in .gitignore (may leak credentials)"
    ((FAILURES++))
fi
echo ""

# Summary
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ $FAILURES -eq 0 ]; then
    echo -e "${GREEN}✅ Story 1.1 Setup Complete!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Create Supabase project at https://app.supabase.com"
    echo "2. Update .env.local with your project credentials"
    echo "3. Deploy schema: supabase db push"
    echo "4. Configure auth: Enable Email + Apple Sign-In in dashboard"
    echo ""
    echo "See SUPABASE_SETUP.md for detailed instructions."
    exit 0
else
    echo -e "${RED}❌ Setup Incomplete${NC}"
    echo ""
    echo "Found $FAILURES issue(s). Please review errors above."
    exit 1
fi
