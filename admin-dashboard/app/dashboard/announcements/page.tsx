import { admin } from '@/lib/supabase';
import { redirect } from 'next/navigation';

export const dynamic = 'force-dynamic';

async function send(formData: FormData) {
  'use server';
  const audience = String(formData.get('audience') ?? 'all');
  const title = String(formData.get('title') ?? '').trim();
  const body = String(formData.get('body') ?? '').trim();
  if (!title || !body) redirect('/dashboard/announcements?e=1');

  const db = admin();
  let q = db.from('profiles').select('fcm_token').not('fcm_token', 'is', null);
  if (audience !== 'all') q = q.eq('role', audience);
  const { data } = await q;

  const url = `${process.env.SUPABASE_URL}/functions/v1/notify`;
  const { data: sec } = await db
    .from('app_secrets').select('value').eq('key', 'fn_secret').maybeSingle();
  const secret = (sec?.value as string) ?? '';
  let sent = 0;
  await Promise.all((data ?? []).map(async (r: any) => {
    try {
      const res = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'x-fn-secret': secret },
        body: JSON.stringify({ token: r.fcm_token, title, body }),
      });
      if (res.ok) sent++;
    } catch { /* ignore individual failures */ }
  }));
  redirect(`/dashboard/announcements?sent=${sent}`);
}

export default async function AnnouncementsPage({
  searchParams,
}: { searchParams: Promise<{ sent?: string; e?: string }> }) {
  const { sent, e } = await searchParams;
  return (
    <>
      <h1>Announcements</h1>
      <div className="sub">Send a push notification to customers or drivers</div>
      {sent && <p className="pill ok" style={{ display: 'inline-block' }}>Sent to {sent} devices ✓</p>}
      {e && <p className="pill danger" style={{ display: 'inline-block' }}>Title and message required</p>}
      <form action={send} className="card" style={{ maxWidth: 520, marginTop: 12 }}>
        <label style={{ fontSize: 13 }}>Audience</label>
        <select name="audience" style={{ display: 'block', width: '100%', padding: 8, margin: '6px 0 12px', borderRadius: 8, border: '1px solid var(--line)' }}>
          <option value="all">Everyone</option>
          <option value="customer">Customers</option>
          <option value="driver">Drivers</option>
        </select>
        <input name="title" placeholder="Title" style={{ display: 'block', width: '100%', padding: 10, marginBottom: 10, borderRadius: 8, border: '1px solid var(--line)' }} />
        <textarea name="body" placeholder="Message…" rows={3} style={{ display: 'block', width: '100%', padding: 10, marginBottom: 12, borderRadius: 8, border: '1px solid var(--line)' }} />
        <button className="btn" type="submit">Send push</button>
      </form>
      <p className="sub" style={{ marginTop: 10 }}>Note: iOS delivery needs an APNs key (paid Apple account). Android delivers now.</p>
    </>
  );
}
