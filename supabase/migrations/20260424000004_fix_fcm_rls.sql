-- Fix RLS policies for fcm_tokens to ensure reliable registration
-- This migration ensures that users can explicitly insert and update their own tokens.

DROP POLICY IF EXISTS "Users can manage their own tokens" ON public.fcm_tokens;

CREATE POLICY "Users can insert their own tokens"
    ON public.fcm_tokens FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own tokens"
    ON public.fcm_tokens FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can select their own tokens"
    ON public.fcm_tokens FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own tokens"
    ON public.fcm_tokens FOR DELETE
    USING (auth.uid() = user_id);

-- Ensure service role can do everything (usually default but good to be explicit for functions)
ALTER TABLE public.fcm_tokens FORCE ROW LEVEL SECURITY;
ALTER TABLE public.fcm_tokens ENABLE ROW LEVEL SECURITY;
