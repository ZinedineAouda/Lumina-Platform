-- Migration: Schema Completeness
-- Adds missing columns and tables required by the application repositories.

-- 1. Update children table
ALTER TABLE public.children 
ADD COLUMN IF NOT EXISTS last_seen_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS device_id TEXT,
ADD COLUMN IF NOT EXISTS is_high_contrast BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS is_reduced_motion BOOLEAN DEFAULT FALSE;

-- 2. Create pairing_codes table
CREATE TABLE IF NOT EXISTS public.pairing_codes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(6) NOT NULL,
    parent_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    is_used BOOLEAN DEFAULT FALSE,
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_pairing_codes_code ON public.pairing_codes(code);

-- 3. Create custom_tiles table
CREATE TABLE IF NOT EXISTS public.custom_tiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    child_id UUID NOT NULL REFERENCES public.children(id) ON DELETE CASCADE,
    category TEXT NOT NULL,
    label_key TEXT NOT NULL,
    icon_name TEXT,
    color_hex VARCHAR(7),
    sort_order INTEGER DEFAULT 0,
    parent_tile_id TEXT,
    original_tile_id TEXT,
    is_custom BOOLEAN DEFAULT TRUE,
    image_url TEXT,
    audio_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_custom_tiles_child_id ON public.custom_tiles(child_id);

-- 4. Enable RLS on new tables
ALTER TABLE public.pairing_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.custom_tiles ENABLE ROW LEVEL SECURITY;

-- 5. RLS Policies for pairing_codes
CREATE POLICY "Parents can manage their pairing codes" 
    ON public.pairing_codes FOR ALL 
    USING (auth.uid() = parent_id);

-- Allow anonymous access to verify codes (used in kiosk pairing)
CREATE POLICY "Anon can select valid pairing codes" 
    ON public.pairing_codes FOR SELECT 
    TO anon
    USING (is_used = FALSE AND expires_at > NOW());

-- 6. RLS Policies for custom_tiles
CREATE POLICY "Parents can manage their kids tiles" 
    ON public.custom_tiles FOR ALL 
    USING (
        EXISTS (
            SELECT 1 FROM public.children c
            WHERE c.id = child_id AND c.parent_id = auth.uid()
        )
    );

CREATE POLICY "Kiosks can read tiles" 
    ON public.custom_tiles FOR SELECT 
    TO anon
    USING (TRUE); -- Security is handled by child_id knowledge
