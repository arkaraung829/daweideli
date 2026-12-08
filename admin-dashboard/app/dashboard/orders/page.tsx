import { admin } from '@/lib/supabase';

export const dynamic = 'force-dynamic';

const pill: Record<string, string> = {
  searching: 'pend', matched: 'new', driver_arriving: 'new', picked_up: 'new',
  in_transit: 'new', delivered: 'ok', completed: 'ok', cancelled: 'danger',
  failed: 'danger', no_driver: 'danger',
};

export default async function OrdersPage() {
  const db = admin();
  const { data: orders } = await db
    .from('orders')
    .select('id, pickup_label, dropoff_label, delivery_fee, status, created_at')
    .order('created_at', { ascending: false })
    .limit(100);

  return (
    <>
      <h1>Orders</h1>
      <div className="sub">{orders?.length ?? 0} most recent</div>
      {!orders?.length ? (
        <p className="sub">No orders yet.</p>
      ) : (
        <table>
          <thead>
            <tr><th>#</th><th>Route</th><th>Fee (Ks)</th><th>Status</th><th>Created</th></tr>
          </thead>
          <tbody>
            {orders.map((o) => (
              <tr key={o.id}>
                <td><a href={`/dashboard/orders/${o.id}`}>{o.id}</a></td>
                <td>{(o.pickup_label ?? 'A')} → {(o.dropoff_label ?? 'B')}</td>
                <td>{o.delivery_fee?.toLocaleString()}</td>
                <td><span className={`pill ${pill[o.status] ?? ''}`}>{o.status}</span></td>
                <td>{new Date(o.created_at).toLocaleString()}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
