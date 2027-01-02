// Chrono·Nav Live — Supabase Edge Function "billing"
// Called by the app for owners and admins: open Paddle's customer portal (invoices, card, cancel)
// or change the number of paid seats. Deploy with "Verify JWT" ON.
// Secrets needed (Edge Functions → Secrets):
//   PADDLE_API_KEY = a Paddle API key (Developer tools → Authentication), PADDLE_ENV = sandbox or live
import { createClient } from 'npm:@supabase/supabase-js@2';

const URL_ = Deno.env.get('SUPABASE_URL')!, ANON = Deno.env.get('SUPABASE_ANON_KEY')!, SERVICE = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const API = (Deno.env.get('PADDLE_ENV') ?? 'sandbox') === 'live' ? 'https://api.paddle.com' : 'https://sandbox-api.paddle.com';
const KEY = Deno.env.get('PADDLE_API_KEY') ?? '';
const ORIGINS = ['https://chrononavlive.com', 'https://digitalheadsservices-cloud.github.io', 'http://localhost:8765'];

const cors = (req: Request) => {
  const o = req.headers.get('origin') ?? '';
  return { 'Access-Control-Allow-Origin': ORIGINS.includes(o) ? o : ORIGINS[0], 'Access-Control-Allow-Headers': 'authorization, apikey, content-type, x-client-info',
           'Access-Control-Allow-Methods': 'POST, OPTIONS', 'Vary': 'Origin' };
};
const reply = (req: Request, body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors(req), 'Content-Type': 'application/json' } });
const paddle = (path: string, init: RequestInit = {}) =>
  fetch(API + path, { ...init, headers: { Authorization: `Bearer ${KEY}`, 'Content-Type': 'application/json' } }).then(async r => ({ ok: r.ok, body: await r.json().catch(() => ({})) }));

Deno.serve(async req => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors(req) });
  if (req.method !== 'POST') return reply(req, { error: 'Method not allowed' }, 405);
  if (!KEY) return reply(req, { error: 'Billing is not set up yet.' }, 503);

  const { action, org_id, seats } = await req.json().catch(() => ({}));
  // who is calling, and may they manage billing for this company?
  const asUser = createClient(URL_, ANON, { global: { headers: { Authorization: req.headers.get('authorization') ?? '' } }, auth: { persistSession: false } });
  const { data: isAdmin, error: roleErr } = await asUser.rpc('is_admin', { p_org: org_id });
  if (roleErr || !isAdmin) return reply(req, { error: 'Only the owner or an admin can manage billing.' }, 403);

  const db = createClient(URL_, SERVICE, { auth: { persistSession: false } });
  const { data: org } = await db.from('orgs').select('paddle_customer_id, paddle_subscription_id').eq('id', org_id).single();
  if (!org?.paddle_subscription_id) return reply(req, { error: 'This company has no subscription yet.' }, 400);

  if (action === 'portal') {
    const r = await paddle(`/customers/${org.paddle_customer_id}/portal-sessions`, { method: 'POST', body: JSON.stringify({ subscription_ids: [org.paddle_subscription_id] }) });
    const url = r.body?.data?.urls?.general?.overview;
    return url ? reply(req, { url }) : reply(req, { error: 'Could not open the billing portal.' }, 502);
  }

  if (action === 'seats') {
    const n = Math.floor(Number(seats));
    const { count } = await db.from('members').select('user_id', { count: 'exact', head: true }).eq('org_id', org_id);
    if (!(n >= Math.max(1, count ?? 1) && n <= 10000)) return reply(req, { error: `Choose between ${count ?? 1} (people in the company now) and 10000 seats.` }, 400);
    const sub = await paddle(`/subscriptions/${org.paddle_subscription_id}`);
    const priceId = sub.body?.data?.items?.[0]?.price?.id;
    if (!priceId) return reply(req, { error: 'Could not read the subscription.' }, 502);
    const r = await paddle(`/subscriptions/${org.paddle_subscription_id}`, { method: 'PATCH',
      body: JSON.stringify({ items: [{ price_id: priceId, quantity: n }], proration_billing_mode: 'prorated_immediately' }) });
    return r.ok ? reply(req, { ok: true, seats: n }) : reply(req, { error: r.body?.error?.detail ?? 'Paddle refused the change.' }, 502);
  }

  return reply(req, { error: 'Unknown action' }, 400);
});
