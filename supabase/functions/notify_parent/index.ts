import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import * as djwt from 'https://deno.land/x/djwt@v2.8/mod.ts'

// Edge function to send push notifications via FCM HTTP v1
// Triggered by a webhook on the `actions` table.

const SERVICE_ACCOUNT_JSON = Deno.env.get('FCM_SERVICE_ACCOUNT')
const PROJECT_URL = Deno.env.get('SUPABASE_URL')!
const SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!

async function getAccessToken(serviceAccount: any) {
  console.log('[getAccessToken] Starting OAuth2 flow for:', serviceAccount.client_email);
  
  const jwtPayload = {
    iss: serviceAccount.client_email,
    scope: 'https://www.googleapis.com/auth/cloud-platform',
    aud: 'https://oauth2.googleapis.com/token',
    exp: Math.floor(Date.now() / 1000) + 3600,
    iat: Math.floor(Date.now() / 1000),
  }

  // Robust PEM parsing
  const pem = serviceAccount.private_key
  if (!pem) throw new Error('Missing private_key in service account');

  console.log('[getAccessToken] Parsing private key...');
  const pemHeader = "-----BEGIN PRIVATE KEY-----";
  const pemFooter = "-----END PRIVATE KEY-----";
  
  let pemContents = pem;
  if (pemContents.includes(pemHeader)) {
    pemContents = pemContents.split(pemHeader)[1].split(pemFooter)[0];
  }
  
  // Remove any whitespace, newlines, or escaped newlines (\n)
  pemContents = pemContents.replace(/\s+/g, '').replace(/\\n/g, '');
  
  const binaryDerString = atob(pemContents)
  const binaryDer = new Uint8Array(binaryDerString.length)
  for (let i = 0; i < binaryDerString.length; i++) {
    binaryDer[i] = binaryDerString.charCodeAt(i)
  }

  const key = await crypto.subtle.importKey(
    'pkcs8',
    binaryDer,
    {
      name: 'RSASSA-PKCS1-v1_5',
      hash: 'SHA-256',
    },
    false,
    ['sign']
  )

  const jwt = await djwt.create({ alg: 'RS256', typ: 'JWT' }, jwtPayload, key)
  console.log('[getAccessToken] JWT created successfully');

  const response = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }),
  })

  const data = await response.json()
  if (!response.ok) {
    console.error('[getAccessToken] Google OAuth2 error:', data);
    throw new Error(`OAuth2 failed: ${JSON.stringify(data)}`);
  }

  console.log('[getAccessToken] Access token acquired');
  return data.access_token
}

serve(async (req) => {
  const startTime = Date.now();
  console.log('--- NOTIFY PARENT START ---');
  
  try {
    // 1. Check basic environment
    if (!PROJECT_URL || !SERVICE_ROLE_KEY) {
      console.error('CRITICAL: Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY');
      return new Response('Server configuration error', { status: 500 });
    }

    if (!SERVICE_ACCOUNT_JSON) {
      console.error('CRITICAL: FCM_SERVICE_ACCOUNT secret is missing!');
      return new Response('FCM credentials not configured', { status: 500 });
    }

    // 2. Parse payload
    let payload;
    try {
      payload = await req.json();
    } catch (e) {
      console.error('ERROR: Failed to parse request JSON:', e);
      return new Response('Invalid JSON payload', { status: 400 });
    }

    console.log('Event Type:', payload.type);
    if (payload.type !== 'INSERT') {
      console.log('Skipping non-INSERT event');
      return new Response('Not an insert event', { status: 200 });
    }

    const action = payload.record;
    if (!action || !action.child_id) {
      console.error('ERROR: Missing record or child_id in payload');
      return new Response('Invalid record payload', { status: 400 });
    }

    console.log(`Processing action: ${action.id} (Category: ${action.category})`);
    console.log(`Target child: ${action.child_id}`);

    // 3. Initialize Supabase
    const supabase = createClient(PROJECT_URL, SERVICE_ROLE_KEY);

    // 4. Find the child and their parent
    const { data: childData, error: childError } = await supabase
      .from('children')
      .select('parent_id, name')
      .eq('id', action.child_id)
      .single();

    if (childError || !childData) {
      console.error('ERROR: Child/Parent lookup failed:', childError);
      return new Response('Child or Parent association not found', { status: 404 });
    }

    const parentId = childData.parent_id;
    if (!parentId) {
      console.log('INFO: Child has no parent_id. Stopping.');
      return new Response('No parent assigned', { status: 200 });
    }

    console.log(`Found parent: ${parentId} for child: ${childData.name}`);

    // 5. Get Parent's FCM tokens
    const { data: tokens, error: tokenError } = await supabase
      .from('fcm_tokens')
      .select('token')
      .eq('user_id', parentId);

    if (tokenError) {
      console.error('ERROR: Failed to fetch FCM tokens:', tokenError);
      return new Response('Database error fetching tokens', { status: 500 });
    }

    if (!tokens || tokens.length === 0) {
      console.log(`INFO: No FCM tokens found for parent ${parentId}. (Parent needs to open app)`);
      return new Response(JSON.stringify({ success: true, message: 'No tokens registered' }), { 
        status: 200,
        headers: { 'Content-Type': 'application/json' }
      });
    }

    console.log(`Found ${tokens.length} registered device(s) for parent.`);

    // 6. Get OAuth2 Access Token
    let serviceAccount;
    try {
      serviceAccount = JSON.parse(SERVICE_ACCOUNT_JSON);
    } catch (e) {
      console.error('CRITICAL: FCM_SERVICE_ACCOUNT is not valid JSON!');
      return new Response('Invalid service account config', { status: 500 });
    }

    if (!serviceAccount.project_id) {
      console.error('CRITICAL: project_id missing in service account JSON');
      return new Response('Incomplete FCM configuration', { status: 500 });
    }

    const accessToken = await getAccessToken(serviceAccount);

    // 7. Send notifications to all devices
    const results = [];
    const fcmUrl = `https://fcm.googleapis.com/v1/projects/${serviceAccount.project_id}/messages:send`;

    // Prepare content
    let title = 'Spectrum Voice Alert';
    let body = `${childData.name} used the app.`;
    
    if (action.category === 'need') {
      title = '📢 Urgent Need';
      body = `${childData.name} needs: ${action.label_key || 'Help'}`;
    } else if (action.category === 'feeling') {
      title = '😊 Feeling Update';
      body = `${childData.name} is feeling: ${action.label_key || 'something'}`;
    } else if (action.category === 'solution') {
      title = '💡 Solution Selected';
      body = `${childData.name} chose: ${action.label_key}`;
    }

    // 7. Send notification to ALL parent tokens
    console.log(`Sending notifications to ${tokens.length} parent devices...`);
    
    const sendResults = await Promise.all(tokens.map(async (t: { token: string }) => {
      const parentToken = t.token;
      
      // We include the `notification` block so FCM handles it natively in the background, bypassing Doze mode!
      // We set `android.notification.channel_id` so FCM uses our custom high-priority channels created in Flutter.
      const message = {
        message: {
          token: parentToken,
          notification: {
            title: String(title),
            body: String(body),
          },
          android: {
            priority: 'HIGH',
            direct_boot_ok: true,
            notification: {
              channel_id: action.category === 'need' ? 'urgent_needs' : 'child_activity',
              click_action: 'FLUTTER_NOTIFICATION_CLICK',
              color: action.category === 'need' ? '#EB5757' : '#10B981',
              sound: 'default',
              default_sound: true,
              default_vibrate_timings: true,
              notification_priority: 'PRIORITY_MAX',
              visibility: 'PUBLIC',
              ticker: String(title),
            }
          },
          apns: {
            headers: {
              'apns-priority': '10',
              'apns-push-type': 'alert',
            },
            payload: {
              aps: {
                alert: {
                  title: String(title),
                  body: String(body),
                },
                sound: 'default',
                'content-available': 1,
                'mutable-content': 1,
              }
            }
          },
          data: {
            title: String(title),
            body: String(body),
            actionId: String(action.id),
            childId: String(action.child_id),
            category: String(action.category),
            childName: String(childData.name),
            click_action: 'FLUTTER_NOTIFICATION_CLICK',
          }
        }
      };

      try {
        const response = await fetch(fcmUrl, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${accessToken}`,
          },
          body: JSON.stringify(message),
        });

        const result = await response.json();
        if (!response.ok) {
          console.error(`FCM send failed for token ${parentToken.substring(0, 10)}...:`, result);
          return { token: parentToken, success: false, error: result };
        }
        return { token: parentToken, success: true };
      } catch (e) {
        console.error(`FCM fetch error for token ${parentToken.substring(0, 10)}...:`, e);
        return { token: parentToken, success: false, error: e.message };
      }
    }));

    const duration = Date.now() - startTime;
    console.log(`--- NOTIFY PARENT END (${duration}ms) ---`);

    return new Response(JSON.stringify({ 
      success: true, 
      processed_devices: tokens.length,
      results: sendResults 
    }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' }
    });

  } catch (err) {
    console.error('CRITICAL ERROR in notify_parent:', err);
    return new Response(JSON.stringify({ 
      error: 'Internal Server Error', 
      message: err.message,
      stack: err.stack
    }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
