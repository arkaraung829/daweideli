import { admin } from '@/lib/supabase';

export const dynamic = 'force-dynamic';

export default async function ReportsPage() {
  const db = admin();
  // Pull recent orders and aggregate in-process (fine at pilot volume).
  const { data: orders } = await db
    .from('orders')
    .select('status, delivery_fee, created_at')
    .order('created_at', { ascending: false })
    .limit(2000);

  const rows = orders ?? [];
  const total = rows.length;
  const completed = rows.filter((o) => ['delivered', 'completed'].includes(o.status)).length;
  const cancelled = rows.filter((o) => ['cancelled', 'failed', 'no_driver'].includes(o.status)).length;
  const revenue = rows
    .filter((o) => ['delivered', 'completed'].includes(o.status))
    .reduce((s, o) => s + (o.delivery_fee ?? 0), 0);
  const completionPct = total ? Math.round((completed / total) * 100) : 0;

  // last 7 days counts
  const byDay: Record<string, number> = {};
  for (let i = 6; i >= 0; i--) {
    const d = new Date(); d.setDate(d.getDate() - i);
    byDay[d.toISOString().slice(0, 10)] = 0;
  }
  for (const o of rows) {
    const k = o.created_at.slice(0, 10);
    if (k in byDay) byDay[k]++;
  }
  const max = Math.max(1, ...Object.values(byDay));

  return (
    <>
      <h1>Reports</h1>
      <div className="sub">Across the last {total} orders</div>
      <div className="kpis">
        <div className="kpi"><div className="v">{total}</div><div className="l">Orders</div></div>
        <div className="kpi"><div className="v">{completed}</div><div className="l">Completed</div></div>
        <div className="kpi"><div className="v">{completionPct}%</div><div className="l">Completion rate</div></div>
        <div className="kpi"><div className="v">{(revenue / 1000).toFixed(0)}k</div><div className="l">Fees (Ks)</div></div>
      </div>
      <div className="card" style={{ maxWidth: 'none' }}>
        <b style={{ fontSize: 13 }}>Orders — last 7 days</b>
        <div style={{ display: 'flex', alignItems: 'flex-end', gap: 8, height: 120, marginTop: 10 }}>
          {Object.entries(byDay).map(([day, n]) => (
            <div key={day} style={{ flex: 1, textAlign: 'center' }}>
              <div style={{
                height: `${(n / max) * 90}px`, background: 'var(--accent)',
                borderRadius: '4px 4px 0 0', minHeight: 2,
              }} />
              <div style={{ fontSize: 10, color: 'var(--muted)', marginTop: 4 }}>{day.slice(5)}</div>
              <div style={{ fontSize: 11, fontWeight: 700 }}>{n}</div>
            </div>
          ))}
        </div>
      </div>
      <p className="sub" style={{ marginTop: 12 }}>Cancelled / failed: {cancelled}</p>
    </>
  );
}
