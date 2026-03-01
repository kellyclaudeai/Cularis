-- Cularis Initial Schema Migration
-- Creates restaurants table with RLS policies, full-text search function, and indexes

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create restaurants table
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

-- Create indexes for performance
CREATE INDEX idx_restaurants_user_id ON restaurants(user_id);
CREATE INDEX idx_restaurants_date_saved ON restaurants(date_saved DESC);
CREATE INDEX idx_restaurants_coverage_status ON restaurants(coverage_status);

-- Create GIN index for full-text search
CREATE INDEX idx_restaurants_search ON restaurants USING gin(
    to_tsvector('english', 
        coalesce(name, '') || ' ' || 
        coalesce(editorial_notes, '') || ' ' || 
        coalesce(array_to_string(tags, ' '), '')
    )
);

-- Enable Row-Level Security
ALTER TABLE restaurants ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Users can read their own restaurants
CREATE POLICY "Users can read own restaurants"
    ON restaurants FOR SELECT
    USING (auth.uid() = user_id);

-- RLS Policy: Users can insert their own restaurants
CREATE POLICY "Users can insert own restaurants"
    ON restaurants FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- RLS Policy: Users can update their own restaurants
CREATE POLICY "Users can update own restaurants"
    ON restaurants FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- RLS Policy: Users can delete their own restaurants
CREATE POLICY "Users can delete own restaurants"
    ON restaurants FOR DELETE
    USING (auth.uid() = user_id);

-- Create updated_at timestamp trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to auto-update updated_at column
CREATE TRIGGER update_restaurants_updated_at
    BEFORE UPDATE ON restaurants
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Create full-text search function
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

-- Grant execute permission on search function to authenticated users
GRANT EXECUTE ON FUNCTION search_restaurants(TEXT) TO authenticated;

-- Create comment documentation
COMMENT ON TABLE restaurants IS 'Professional restaurant knowledge base records';
COMMENT ON COLUMN restaurants.coverage_status IS 'Restaurant coverage workflow stage';
COMMENT ON COLUMN restaurants.source_type IS 'Attribution for where recommendation came from';
COMMENT ON COLUMN restaurants.source_detail IS 'Detailed attribution (friend name, publication, handle, etc.)';
COMMENT ON COLUMN restaurants.editorial_notes IS 'Rich text editorial notes for professional use';
COMMENT ON COLUMN restaurants.tags IS 'User-defined tags for organization';
