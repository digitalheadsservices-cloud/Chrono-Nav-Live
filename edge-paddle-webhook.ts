// Chrono·Nav Live — Supabase Edge Function "paddle-webhook"
// Paddle calls this after every subscription change. It checks Paddle's signature, then updates the
// company's plan, status and seats. Deploy with "Verify JWT" turned OFF (Paddle has no Supabase login).
// Secret needed (Edge Functions → Secrets): PADDLE_WEBHOOK_SECRET = the endpoint's secret key from Paddle.
import { createClient } from 'npm:@supabase/supabase-js@2';

const SECRET = Deno.env.get('PADDLE_WEBHOOK_SECRET') ?? '';
const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

async function signed(raw: string, header: string | null): Promise<boolean> {
  if (!SECRET || !header) return false;
  const parts = Object.fromEntries(header.split(';').map(p => p.split('=') as [string, string]));
  const ts = parts.ts, h1 = parts.h1;
  if (!ts || !h1 || Math.abs(Date.now() / 1000 - Number(ts)) > 300) return false;   // reject old or replayed calls
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(SECRET), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const mac = new Uint8Array(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(`${ts}:${raw}`)));
  const hex = [...mac].map(b => b.toString(16).padStart(2, '0')).join('');
  if (hex.length !== h1.length) return false;
  let diff = 0; for (let i = 0; i < hex.length; i++) diff |= hex.charCodeAt(i) ^ h1.charCodeAt(i);   // constant-time compare
  return diff === 0;
}

Deno.serve(async req => {
  if (req.method !== 'POST') return new Response('Method not allowed', { status: 405 });
  const raw = await req.text();
  if (!(await signed(raw, req.headers.get('paddle-signature')))) return new Response('Bad signature', { status: 401 });

  let ev: any; try { ev = JSON.parse(raw); } catch { return new Response('Bad JSON', { status: 400 }); }
  const type: string = ev.event_type ?? '', d = ev.data ?? {};
  if (!type.startsWith('subscription.')) return new Response('ignored');

  const org = d.custom_data?.org_id;
  if (!org || !UUID.test(org)) return new Response('no company on this subscription');

  const { data: cur } = await db.from('orgs').select('id, paddle_event_at').eq('id', org).maybeSingle();
  if (!cur) return new Response('unknown company');
  const at = ev.occurred_at ?? new Date().toISOString();
  if (cur.paddle_event_at && new Date(cur.paddle_event_at) > new Date(at)) return new Response('older event, skipped');

  const item = (d.items ?? [])[0] ?? {};
  const seats = Math.max(1, Math.min(10000, Number(item.quantity) || 1));
  const { error } = await db.from('orgs').update({
    sub_status: d.status ?? null,
    seats,
    billing_interval: item.price?.billing_cycle?.interval ?? null,
    current_period_end: d.current_billing_period?.ends_at ?? null,
    paddle_customer_id: d.customer_id ?? null,
    paddle_subscription_id: d.id ?? null,
    paddle_event_at: at,
  }).eq('id', org);
  if (error) { console.error(error.message); return new Response('update failed', { status: 500 }); }   // Paddle retries
  return new Response('ok');
});
