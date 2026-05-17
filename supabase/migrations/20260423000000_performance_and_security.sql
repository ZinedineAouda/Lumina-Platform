-- Spectrum Voice Connect: Performance and Security Upgrades
-- Phase 3: Core Architecture & Testing

-- 1. Performance: Add Indexes for Clinical Analytics
-- These indexes accelerate longitudinal queries and pattern discovery in AnalysisEngine.

-- Index for per-child action history (most common query)
CREATE INDEX IF NOT EXISTS idx_actions_child_id_created_at 
ON public.actions (child_id, created_at DESC);

-- Index for category-based analysis (e.g., Needs vs Feelings over time)
CREATE INDEX IF NOT EXISTS idx_actions_category_created_at 
ON public.actions (category, created_at DESC);

-- Index for intensity monitoring (Dysregulation Cycles)
CREATE INDEX IF NOT EXISTS idx_actions_intensity_created_at
ON public.actions (intensity, created_at DESC) 
WHERE intensity = 'high';


-- 2. Security: Harden RLS Policies
-- Current "Kiosks can insert actions" is too open.

-- Drop the old overly-broad policy
DROP POLICY IF EXISTS "Kiosks can insert actions" ON public.actions;

-- New hardened policy: Only allow insertion if the child_id is valid
-- In a real production app, we would also verify a pairing_token via RPC or custom claim,
-- but for now, we'll ensure the child_id must exist in the children table.
CREATE POLICY "Validated kiosks can insert actions"
ON public.actions FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.children
    WHERE id = child_id
  )
);

-- Ensure parents can only view children they own (hardening existing policy)
-- The initial migration had "Parents can manage their kids", which is good.
-- We'll add a specific policy for child updates to ensure parent_id can't be changed.
CREATE POLICY "Parents can only update their own kids"
ON public.children FOR UPDATE
USING (auth.uid() = parent_id)
WITH CHECK (auth.uid() = parent_id);


-- 3. Maintenance: Statistics for Query Planner
ANALYZE public.actions;
ANALYZE public.children;
