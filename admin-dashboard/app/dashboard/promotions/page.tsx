import { admin } from '@/lib/supabase';
import { revalidatePath } from 'next/cache';

export const dynamic = 'force-dynamic';

async function createPromo(formData: FormData) {
  'use server';
  const code = String(formData.get('code') ?? '').trim().toUpperCase();
  if (!code) return;
  await admin().from('promo_codes').insert({
    code,
    description: String(formData.get('description') ?? ''),
    discount_kyat: Number(formData.get('discount_kyat') ?? 0),
    discount_pct: Number(formData.get('discount_pct') ?? 0),
    max_uses: formData.get('max_uses') ? Number(formData.get('max_uses')) : null,
  });
  revalidatePath('/dashboard/promotions');
}

async function toggleActive(formData: FormData) {
  'use server';
  const id = String(formData.get('id'));
  const active = formData.get('active') === 'true';
  await admin().from('promo_codes').update({ active: !active }).eq('id', id);
  revalidatePath('/dashboard/promotions');
}

export default async function PromotionsPage() {
  const { data: rows } = await admin()
    .from('promo_codes').select('*').order('created_at', { ascending: false });

  return (
    <>
      <h1>Promotions</h1>
      <div className="sub">Promo codes customers can apply to the delivery fee</div>

      <form action={createPromo} className="card" style={{ maxWidth: 'none', marginBottom: 18 }}>
        <b style={{ fontSize: 13 }}>New promo code</b>
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginTop: 8 }}>
          <input name="code" placeholder="CODE" style={{ textTransform: 'uppercase' }} />
          <input name="description" placeholder="Description" />
          <input name="discount_kyat" type="number" placeholder="Ks off" style={{ width: 90 }} />
          <input name="discount_pct" type="number" placeholder="% off" style={{ width: 80 }} />
          <input name="max_uses" type="number" placeholder="Max uses" style={{ width: 90 }} />
          <button className="btn" type="submit">Create</button>
        </div>
      </form>

      {!rows?.length ? <p className="sub">No promo codes yet.</p> : (
        <table>
          <thead><tr><th>Code</th><th>Discount</th><th>Used</th><th>Status</th><th></th></tr></thead>
          <tbody>
            {rows.map((p) => (
              <tr key={p.id}>
                <td><b>{p.code}</b></td>
                <td>{p.discount_pct > 0 ? `${p.discount_pct}%` : `${(p.discount_kyat ?? 0).toLocaleString()} Ks`}</td>
                <td>{p.used_count}{p.max_uses ? `/${p.max_uses}` : ''}</td>
                <td>{p.active ? <span className="pill ok">active</span> : <span className="pill pend">off</span>}</td>
                <td>
                  <form action={toggleActive} style={{ display: 'inline' }}>
                    <input type="hidden" name="id" value={p.id} />
                    <input type="hidden" name="active" value={String(p.active)} />
                    <button className="btn ghost" type="submit">{p.active ? 'Disable' : 'Enable'}</button>
                  </form>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
