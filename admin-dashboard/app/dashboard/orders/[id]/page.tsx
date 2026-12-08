import { admin } from '@/lib/supabase';
import { revalidatePath } from 'next/cache';
import { redirect } from 'next/navigation';

export const dynamic = 'force-dynamic';

async function cancelOrder(formData: FormData) {
  'use server';
  const id = Number(formData.get('id'));
  await admin().from('orders').update({ status: 'cancelled', cancel_reason: 'admin' }).eq('id', id);
  revalidatePath(`/dashboard/orders/${id}`);
  redirect('/dashboard/orders');
}

export default async function OrderDetail({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const db = admin();
  const { data: o } = await db.from('orders').select('*').eq('id', id).single();
  if (!o) return <p>Order not found.</p>;
  const { data: events } = await db
    .from('status_events').select('status, created_at').eq('order_id', id)
    .order('created_at', { ascending: true });

  const active = ['searching','matched','driver_arriving','picked_up','in_transit'].includes(o.status);

  return (
    <>
      <h1>Order #{o.id}</h1>
      <div className="sub"><a href="/dashboard/orders">← all orders</a></div>
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 18 }}>
        <div className="card" style={{ maxWidth: 'none' }}>
          <div className="row"><span>Status</span><b>{o.status}</b></div>
          <div className="row"><span>Pickup (A)</span><b>{o.pickup_label ?? '—'}</b></div>
          <div className="row"><span>Drop-off (B)</span><b>{o.dropoff_label ?? '—'}</b></div>
          <div className="row"><span>Distance</span><span>{o.distance_km} km</span></div>
          <div className="row"><span>Delivery fee</span><b>{o.delivery_fee?.toLocaleString()} Ks</b></div>
          <div className="row"><span>Payment</span><span>{o.fee_payment}</span></div>
          {active && (
            <form action={cancelOrder} style={{ marginTop: 12 }}>
              <input type="hidden" name="id" value={o.id} />
              <button className="btn red" type="submit">Cancel order</button>
            </form>
          )}
        </div>
        <div>
          <div className="card" style={{ maxWidth: 'none' }}>
            <b style={{ fontSize: 13 }}>Timeline</b>
            <div style={{ marginTop: 8, fontSize: 13 }}>
              {events?.map((e, i) => (
                <div key={i} style={{ color: 'var(--muted)' }}>
                  {new Date(e.created_at).toLocaleString()} — <b style={{ color: 'var(--text)' }}>{e.status}</b>
                </div>
              )) ?? '—'}
            </div>
          </div>
          <div className="card" style={{ maxWidth: 'none' }}>
            <b style={{ fontSize: 13 }}>Proof photos</b>
            <div style={{ display: 'flex', gap: 10, marginTop: 8 }}>
              {o.pickup_proof_url
                ? <a href={o.pickup_proof_url} target="_blank">📷 Pickup</a> : <span className="sub">No pickup photo</span>}
              {o.dropoff_proof_url
                ? <a href={o.dropoff_proof_url} target="_blank">📷 Delivered</a> : <span className="sub">No delivery photo</span>}
            </div>
          </div>
        </div>
      </div>
    </>
  );
}
