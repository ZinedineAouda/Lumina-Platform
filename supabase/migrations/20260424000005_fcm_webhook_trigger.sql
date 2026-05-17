-- Migration: FCM Webhook Trigger
-- Sets up the webhook to call the edge function when a new action is logged.

-- 1. Enable pg_net extension
CREATE EXTENSION IF NOT EXISTS "pg_net";

-- 2. Create the trigger function
CREATE OR REPLACE FUNCTION public.on_action_logged()
RETURNS TRIGGER AS $$
DECLARE
  v_url TEXT;
  v_anon_key TEXT;
  v_role TEXT;
BEGIN
  -- Prevent infinite loop: do not trigger if the insert was done by service_role (e.g. from edge function)
  BEGIN
    v_role := current_setting('request.jwt.claims', true)::jsonb->>'role';
  EXCEPTION WHEN OTHERS THEN
    v_role := '';
  END;
  
  IF v_role = 'service_role' THEN
    RETURN NEW;
  END IF;

  -- Construct the webhook. Note: in a real production environment you might use Vault
  -- or use the built-in Supabase Webhooks UI which handles secrets securely.
  -- Here we will rely on a generic project URL. We use a generic POST if needed,
  -- but since local vs prod has different URLs, we can use a hardcoded or configured URL.
  -- For local dev, URL might be http://host.docker.internal:54321/functions/v1/notify_parent
  -- For prod, it's https://ckfqpfvacorodsjxckja.supabase.co/functions/v1/notify_parent

  -- Fallback to the known URL if not set
  v_url := current_setting('app.settings.edge_function_url', true);
  IF v_url IS NULL OR v_url = '' THEN
    v_url := 'https://ckfqpfvacorodsjxckja.supabase.co/functions/v1/notify_parent';
  END IF;

  -- Fallback to the known key if not set
  v_anon_key := current_setting('app.settings.service_role_key', true);
  IF v_anon_key IS NULL OR v_anon_key = '' THEN
    -- If no key is configured in postgres settings, we might fail to authenticate to the function.
    -- Ideally, the key is passed or the function is invoked via the supabase webhook mechanism.
    -- We pass a placeholder if missing so pg_net does not fail on null header.
    v_anon_key := 'MISSING_KEY';
  END IF;

  PERFORM net.http_post(
      url := v_url,
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'Authorization', 'Bearer ' || v_anon_key
      ),
      body := jsonb_build_object(
        'type', 'INSERT',
        'table', 'actions',
        'record', row_to_json(NEW),
        'schema', 'public'
      )
  );

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. Create the trigger
DROP TRIGGER IF EXISTS tr_on_action_logged ON public.actions;
CREATE TRIGGER tr_on_action_logged
  AFTER INSERT ON public.actions
  FOR EACH ROW
  -- Optionally add a condition to only fire when needed
  WHEN (pg_trigger_depth() < 1)
  EXECUTE FUNCTION public.on_action_logged();
