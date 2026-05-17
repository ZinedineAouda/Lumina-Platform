-- Migration: Expand actions table constraints
-- This ensures that all categories and intensities from the application code are accepted.

-- 1. Drop existing category constraint
ALTER TABLE public.actions DROP CONSTRAINT IF EXISTS actions_category_check;

-- 2. Add new category constraint including 'solution' and 'support'
ALTER TABLE public.actions ADD CONSTRAINT actions_category_check 
    CHECK (category IN ('need', 'feeling', 'solution', 'support'));

-- 3. Ensure intensity constraint is correct (it was already matching 'low', 'medium', 'high')
-- But we drop and recreate to be certain.
ALTER TABLE public.actions DROP CONSTRAINT IF EXISTS actions_intensity_check;
ALTER TABLE public.actions ADD CONSTRAINT actions_intensity_check 
    CHECK (intensity IN ('low', 'medium', 'high'));
