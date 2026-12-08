import { admin } from '@/lib/supabase';

export const dynamic = 'force-dynamic';

export default async function DispatchPage() {
  const db = admin();
  const [{ data: active }, { data: online }] = await Promise.all([
    db.from('orders')
      .select('id, pickup_label, dropoff_label, status, driver_id')
      .in('status', ['searching', 'matched', 'driver_arriving', 'picked_up', 'in_transit'])
      .order('created_at', { ascending: false }),
    db.from('drivers')
      .select('id, plate_no, profiles(full_name)')
      .eq('is_online', true),
  ]);

  return (
    <>
      <h1>Live dispatch</h1>
      <div className="sub">{active?.length ?? 0} active orders · {online?.length ?? 0} drivers online</div>
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 18 }}>
        <div>
          <h3>Active orders</h3>
          {!active?.length ? <p className="sub">None.</p> : (
            <table><thead><tr><th>#</th><th>Route</th><th>Status</th></tr></thead><tbody>
              {active.map((o) => (
                <tr key={o.id}>
                  <td><a href={`/dashboard/orders/${o.id}`}>{o.id}</a></td>
                  <td>{(o.pickup_label ?? 'A')} → {(o.dropoff_label ?? 'B')}</td>
                  <td><span className="pill new">{o.status}</span></td>
                </tr>
              ))}
            </tbody></table>
          )}
        </div>
        <div>
          <h3>Drivers online</h3>
          {!online?.length ? <p className="sub">None online.</p> : (
            <table><thead><tr><th>Driver</th><th>Plate</th></tr></thead><tbody>
              {online.map((d: any) => (
                <tr key={d.id}><td>{d.profiles?.full_name ?? '—'}</td><td>{d.plate_no ?? '—'}</td></tr>
              ))}
            </tbody></table>
          )}
        </div>
      </div>
    </>
  );
}
