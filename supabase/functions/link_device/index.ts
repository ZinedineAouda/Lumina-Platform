// Supabase Edge Function: link_device
// Updated: Uses custom secret names (PROJECT_URL, SERVICE_ROLE_KEY)

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

// Using custom names to bypass 'SUPABASE_' reservation in CLI
const PROJECT_URL = Deno.env.get('PROJECT_URL')!
const SERVICE_ROLE_KEY = Deno.env.get('SERVICE_ROLE_KEY')!

serve(async (req) => {
  try {
    const authHeader = req.headers.get('Authorization')
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'Unauthorized' }),
        { status: 401, headers: { 'Content-Type': 'application/json' } }
      )
    }

    const { child_id, secret } = await req.json()
    if (!child_id || !secret) {
      return new Response(
        JSON.stringify({ error: 'child_id and secret are required' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } }
      )
    }

    // Admin client (service role — bypasses RLS for linking)
    const supabase = createClient(PROJECT_URL, SERVICE_ROLE_KEY)

    // Authenticated client to get parent's user ID
    const userClient = createClient(PROJECT_URL, SERVICE_ROLE_KEY, {
      global: { headers: { Authorization: authHeader } },
    })
    const {
      data: { user },
      error: authError,
    } = await userClient.auth.getUser()
    
    if (authError || !user) {
      return new Response(
        JSON.stringify({ error: 'Invalid token' }),
        { status: 401, headers: { 'Content-Type': 'application/json' } }
      )
    }

    // ── Record Creation / Update ─────────────────────────────────────────────
    const { error: dbError } = await supabase
      .from('children')
      .upsert({
        id: child_id,
        parent_id: user.id,
        name: 'New Tablet',
        pairing_code: secret.substring(0, 6),
        qr_token: child_id,
        theme_color: '#10B981',
      }, { onConflict: 'id' });

    if (dbError) throw dbError;

    // ── Broadcast Realtime Event ─────────────────────────────────────────────
    const channel = supabase.channel(`pairing:${child_id}`)
    await channel.send({
      type: 'broadcast',
      event: 'paired',
      payload: { parent_id: user.id, child_id },
    })

    return new Response(
      JSON.stringify({ success: true, child_id, parent_id: user.id }),
      { headers: { 'Content-Type': 'application/json' } }
    )
  } catch (err) {
    return new Response(
      JSON.stringify({ error: err.message }),
      { status: 500, headers: { 'Content-Type': 'application/json' } }
    )
  }
})
