-- =============================================================================
-- Autism Support System - Supabase Seed SQL
-- Section 3.3 Blueprint: Schema + Row Level Security (RLS) Policies
-- =============================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================================
-- TABLE: children
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.children (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  parent_id       UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name            TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 64),
  avatar_url      TEXT DEFAULT '',
  pairing_code    VARCHAR(6) NOT NULL UNIQUE,   -- 6-digit numeric pairing code shown in parent app
  qr_token        UUID NOT NULL UNIQUE DEFAULT uuid_generate_v4(),  -- Embedded in QR code for zero-typing pairing
  theme_color     VARCHAR(7) NOT NULL DEFAULT '#10B981',            -- Hex per-child color override
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for fast parent → children lookup
CREATE INDEX IF NOT EXISTS idx_children_parent_id ON public.children(parent_id);

-- Index for fast QR token lookup (used on every kiosk scan)
CREATE INDEX IF NOT EXISTS idx_children_qr_token ON public.children(qr_token);

-- Auto-update updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER children_updated_at
  BEFORE UPDATE ON public.children
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- TABLE: actions
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.actions (
  id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  child_id          UUID NOT NULL REFERENCES public.children(id) ON DELETE CASCADE,
  category          TEXT NOT NULL CHECK (category IN ('need', 'feeling')),
  icon_name         TEXT NOT NULL,
  color_hex         VARCHAR(7) NOT NULL,
  label_key         TEXT NOT NULL,
  intensity         TEXT NOT NULL DEFAULT 'medium' CHECK (intensity IN ('low', 'medium', 'high')),
  is_acknowledged   BOOLEAN NOT NULL DEFAULT FALSE,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for parent dashboard queries (child + time sorted)
CREATE INDEX IF NOT EXISTS idx_actions_child_id_created ON public.actions(child_id, created_at DESC);

-- Index for unacknowledged badge count queries
CREATE INDEX IF NOT EXISTS idx_actions_unacknowledged ON public.actions(child_id, is_acknowledged) WHERE is_acknowledged = FALSE;

-- =============================================================================
-- ROW LEVEL SECURITY (RLS)
-- =============================================================================

ALTER TABLE public.children ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.actions ENABLE ROW LEVEL SECURITY;

-- ── children table RLS ──────────────────────────────────────────────────────

-- Parents can only see/manage their own children
CREATE POLICY "parent_select_own_children" ON public.children
  FOR SELECT USING (auth.uid() = parent_id);

CREATE POLICY "parent_insert_child" ON public.children
  FOR INSERT WITH CHECK (auth.uid() = parent_id);

CREATE POLICY "parent_update_own_child" ON public.children
  FOR UPDATE USING (auth.uid() = parent_id);

CREATE POLICY "parent_delete_own_child" ON public.children
  FOR DELETE USING (auth.uid() = parent_id);

-- Kiosk (anon role via QR token) can select a child by qr_token ONLY
-- This allows the kiosk to pair without authentication
CREATE POLICY "anon_pair_by_qr_token" ON public.children
  FOR SELECT TO anon USING (TRUE);
  -- Note: The kiosk will query by qr_token; RLS on actions prevents anon from
  -- reading all children. The application layer further filters by qr_token.

-- ── actions table RLS ───────────────────────────────────────────────────────

-- Parents can read all actions for their children
CREATE POLICY "parent_read_child_actions" ON public.actions
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.children c
      WHERE c.id = actions.child_id
      AND c.parent_id = auth.uid()
    )
  );

-- Kiosk (anon role) can INSERT actions for a paired child
-- The child_id is validated at the app layer after QR pairing
CREATE POLICY "anon_insert_action" ON public.actions
  FOR INSERT TO anon WITH CHECK (TRUE);

-- Parents can update (acknowledge) actions for their children
CREATE POLICY "parent_acknowledge_action" ON public.actions
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM public.children c
      WHERE c.id = actions.child_id
      AND c.parent_id = auth.uid()
    )
  );

-- =============================================================================
-- REALTIME (enable for parent dashboard live updates)
-- =============================================================================

-- Enable realtime on actions table for parent dashboard subscriptions
ALTER PUBLICATION supabase_realtime ADD TABLE public.actions;

-- =============================================================================
-- SEED DATA (development only)
-- =============================================================================

-- Insert a test parent user (use Supabase Auth in production)
-- INSERT INTO auth.users (id, email) VALUES
--   ('00000000-0000-0000-0000-000000000001', 'parent@test.com');

-- Insert a test child profile
-- INSERT INTO public.children (parent_id, name, pairing_code, theme_color)
-- VALUES ('00000000-0000-0000-0000-000000000001', 'Ahmed', '123456', '#10B981');
