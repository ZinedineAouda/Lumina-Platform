-- Spectrum Voice: FCM Notifications Setup
-- This migration creates the storage for FCM tokens and the webhook trigger.

-- 1. Create FCM Tokens table
CREATE TABLE IF NOT EXISTS public.fcm_tokens (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    token TEXT NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2. Enable RLS
ALTER TABLE public.fcm_tokens ENABLE ROW LEVEL SECURITY;

-- 3. RLS Policies
-- Users can only see/update their own tokens
CREATE POLICY "Users can manage their own tokens"
    ON public.fcm_tokens FOR ALL
    USING (auth.uid() = user_id);

-- 4. Notification Trigger
-- We recommend setting up the Webhook via the Supabase Dashboard UI for easier management.
-- However, we provide the SQL here for reference or automation.

-- First, ensure the 'net' extension is enabled for HTTP calls if not already
-- CREATE EXTENSION IF NOT EXISTS "pg_net";

-- Note: The actual webhook setup is usually done via the dashboard:
-- Table: actions
-- Event: INSERT
-- Target: Edge Function (notify_parent)
