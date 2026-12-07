import { admin } from '@/lib/supabase';
import { revalidatePath } from 'next/cache';

export const dynamic = 'force-dynamic';

async function savePricing(formData: FormData) {
  'use server';
  const id = String(formData.get('id'));
  const num = (k: string) => Number(formData.get(k));
  await admin().from('pricing_zones').update({
    base_fare: num('base_fare'),
    base_km: num('base_km'),
    per_km_rate: num('per_km_rate'),
    min_fee: num('min_fee'),
    max_fee: num('max_fee'),
    commission_pct: num('commission_pct'),
  }).eq('id', id);
  revalidatePath('/dashboard/pricing');
}

export default async function PricingPage() {
  const db = admin();
  const { data: zone } = await db.from('pricing_zones').select('*').limit(1).single();

  if (!zone) return <p>No pricing zone found.</p>;

  const fields: [string, string][] = [
    ['base_fare', 'Base fare (Ks)'],
    ['base_km', 'Base distance (km)'],
    ['per_km_rate', 'Per km (Ks)'],
    ['min_fee', 'Min fee (Ks)'],
    ['max_fee', 'Max fee (Ks)'],
    ['commission_pct', 'Commission (%)'],
  ];

  return (
    <>
      <h1>Pricing — {zone.name}</h1>
      <div className="sub">Live. Changes take effect immediately for new orders.</div>
      <form action={savePricing} className="card">
        <input type="hidden" name="id" value={zone.id} />
        {fields.map(([k, label]) => (
          <div className="row" key={k}>
            <label>{label}</label>
            <input name={k} defaultValue={String(zone[k])} type="number" step="any" />
          </div>
        ))}
        <button className="btn" type="submit" style={{ marginTop: 14 }}>Save</button>
      </form>
    </>
  );
}
