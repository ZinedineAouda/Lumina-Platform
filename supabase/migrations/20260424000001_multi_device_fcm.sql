-- Migration: Update fcm_tokens to support multiple devices per user
-- This changes the primary key from user_id to a combination of user_id and token.

-- 1. Drop existing primary key and constraints
ALTER TABLE public.fcm_tokens DROP CONSTRAINT IF EXISTS fcm_tokens_pkey;

-- 2. Add a unique constraint on user_id and token
-- This allows a user to have multiple tokens (one per device)
-- but prevents duplicate entries for the same token.
ALTER TABLE public.fcm_tokens ADD CONSTRAINT fcm_tokens_user_id_token_key UNIQUE (user_id, token);

-- 3. Add an ID column as the new primary key (optional but recommended)
ALTER TABLE public.fcm_tokens ADD COLUMN IF NOT EXISTS id UUID PRIMARY KEY DEFAULT gen_random_uuid();

-- 4. Update the upsert logic in the application code next.
