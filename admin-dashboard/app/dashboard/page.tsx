import { admin } from '@/lib/supabase';

export const dynamic = 'force-dynamic';

export default async function DashboardPage() {
  const db = admin();
  const today = new Date();
  today.setHours(0, 0, 0, 0);

  const [{ count: active }, { count: online }, { count: delivered }, { count: drivers }] =
    await Promise.all([
      db.from('orders').select('*', { count: 'exact', head: true })
        .in('status', ['searching', 'matched', 'driver_arriving', 'picked_up', 'in_transit']),
      db.from('drivers').select('*', { count: 'exact', head: true }).eq('is_online', true),
      db.from('orders').select('*', { count: 'exact', head: true })
        .eq('status', 'completed').gte('created_at', today.toISOString()),
      db.from('drivers').select('*', { count: 'exact', head: true }),
    ]);

  const kpis = [
    [active ?? 0, 'Active orders'],
    [online ?? 0, 'Drivers online'],
    [delivered ?? 0, 'Completed today'],
    [drivers ?? 0, 'Total drivers'],
  ] as const;

  return (
    <>
      <h1>Dashboard</h1>
      <div className="sub">Live overview · DaweiDeli operations</div>
      <div className="kpis">
        {kpis.map(([v, l]) => (
          <div className="kpi" key={l}>
            <div className="v">{v}</div>
            <div className="l">{l}</div>
          </div>
        ))}
      </div>
      <p className="sub">
        Connected to Supabase project <b>DaweiDeli</b>. Numbers are live.
      </p>
    </>
  );
}
