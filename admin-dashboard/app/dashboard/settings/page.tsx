import { admin } from '@/lib/supabase';

export const dynamic = 'force-dynamic';

export default async function SettingsPage() {
  const db = admin();
  const [{ count: customers }, { count: drivers }, { count: orders }] = await Promise.all([
    db.from('profiles').select('*', { count: 'exact', head: true }).eq('role', 'customer'),
    db.from('drivers').select('*', { count: 'exact', head: true }),
    db.from('orders').select('*', { count: 'exact', head: true }),
  ]);

  return (
    <>
      <h1>Settings</h1>
      <div className="sub">Platform configuration & access</div>

      <div className="card" style={{ maxWidth: 'none', marginBottom: 14 }}>
        <b style={{ fontSize: 13 }}>Totals</b>
        <div className="row"><span>Customers</span><b>{customers ?? 0}</b></div>
        <div className="row"><span>Drivers</span><b>{drivers ?? 0}</b></div>
        <div className="row"><span>Orders (all time)</span><b>{orders ?? 0}</b></div>
      </div>

      <div className="card" style={{ maxWidth: 'none', marginBottom: 14 }}>
        <b style={{ fontSize: 13 }}>Access</b>
        <p className="sub" style={{ marginTop: 6 }}>
          This dashboard is protected by a shared password (set via the <code>ADMIN_PASSWORD</code>
          environment variable on Cloud Run). For multiple staff with individual logins and roles,
          migrate to Supabase Auth — planned for a later phase.
        </p>
      </div>

      <div className="card" style={{ maxWidth: 'none' }}>
        <b style={{ fontSize: 13 }}>Config shortcuts</b>
        <div className="row"><span>Pricing & fees</span><a href="/dashboard/pricing">Edit →</a></div>
        <div className="row"><span>Promo codes</span><a href="/dashboard/promotions">Manage →</a></div>
        <div className="row"><span>Driver approvals</span><a href="/dashboard/drivers">Review →</a></div>
      </div>
    </>
  );
}
