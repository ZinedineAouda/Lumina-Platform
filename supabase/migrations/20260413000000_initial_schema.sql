-- Autism Support System: Supabase Initial Schema
-- Grand 4D Strategic Blueprint - Section 3.1 Data Architecture

-- 1. Enable UUID Extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Create the `children` table
CREATE TABLE public.children (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    parent_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    avatar_url TEXT DEFAULT '',
    pairing_code TEXT NOT NULL,
    qr_token TEXT NOT NULL,
    theme_color TEXT DEFAULT '#10B981',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. Create the `actions` table
-- This is the grid log where the child posts 'I need water', 'I feel upset', etc.
CREATE TABLE public.actions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    child_id UUID REFERENCES public.children(id) ON DELETE CASCADE NOT NULL,
    category TEXT NOT NULL CHECK (category IN ('need', 'feeling')),
    icon_name TEXT NOT NULL,
    color_hex TEXT NOT NULL,
    label_key TEXT NOT NULL,
    intensity TEXT DEFAULT 'medium' NOT NULL CHECK (intensity IN ('low', 'medium', 'high')),
    is_acknowledged BOOLEAN DEFAULT FALSE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 4. Enable Row Level Security (RLS)
ALTER TABLE public.children ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.actions ENABLE ROW LEVEL SECURITY;

-- 5. RLS Policies for Children
-- Parents can view and edit their own children
CREATE POLICY "Parents can manage their kids" 
  ON public.children FOR ALL 
  USING (auth.uid() = parent_id);

-- Unlinked children (created by kiosk before pairing) are accessible by anyone (anon) 
-- during the pairing flow until they are claimed.
CREATE POLICY "Anon can insert unlinked children" 
  ON public.children FOR INSERT 
  WITH CHECK (parent_id IS NULL);

CREATE POLICY "Anon can view unlinked children" 
  ON public.children FOR SELECT 
  USING (parent_id IS NULL);

-- 6. RLS Policies for Actions
-- Parents can read and update actions for their linked children
CREATE POLICY "Parents can manage actions of their kids" 
  ON public.actions FOR ALL 
  USING (
    EXISTS (
      SELECT 1 FROM public.children c
      WHERE c.id = child_id AND c.parent_id = auth.uid()
    )
  );

-- An anonymous kiosk (child app) can INSERT actions if it knows the child_id
-- We enforce security by ensuring kiosks only know their own UUID token via local storage
CREATE POLICY "Kiosks can insert actions"
  ON public.actions FOR INSERT
  WITH CHECK (true); 

-- 7. Trigger to keep `updated_at` fresh on children
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_children_modtime
    BEFORE UPDATE ON public.children
    FOR EACH ROW
    EXECUTE FUNCTION update_modified_column();

-- 8. Turn on Realtime for `actions`
-- This allows the Parent Dashboard to listen for incoming taps in real-time.
ALTER PUBLICATION supabase_realtime ADD TABLE actions;
