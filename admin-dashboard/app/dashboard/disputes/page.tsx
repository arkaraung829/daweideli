import { admin } from '@/lib/supabase';

export const dynamic = 'force-dynamic';

// Disputes = failed / cancelled orders that may need operator follow-up.
export default async function DisputesPage() {
  const { data: rows } = await admin()
    .from('orders')
    .select('id, pickup_label, dropoff_label, status, cancel_reason, created_at')
    .in('status', ['failed', 'cancelled'])
    .order('created_at', { ascending: false })
    .limit(100);

  return (
    <>
      <h1>Disputes & issues</h1>
      <div className="sub">{rows?.length ?? 0} failed or cancelled orders</div>
      {!rows?.length ? <p className="sub">Nothing to review 🎉</p> : (
        <table>
          <thead><tr><th>#</th><th>Route</th><th>Status</th><th>Reason</th><th>When</th></tr></thead>
          <tbody>
            {rows.map((o) => (
              <tr key={o.id}>
                <td><a href={`/dashboard/orders/${o.id}`}>{o.id}</a></td>
                <td>{(o.pickup_label ?? 'A')} → {(o.dropoff_label ?? 'B')}</td>
                <td><span className={`pill ${o.status === 'failed' ? 'danger' : 'pend'}`}>{o.status}</span></td>
                <td>{o.cancel_reason ?? '—'}</td>
                <td>{new Date(o.created_at).toLocaleString()}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
