import { admin } from '@/lib/supabase';
import { revalidatePath } from 'next/cache';

export const dynamic = 'force-dynamic';

async function markSettled(formData: FormData) {
  'use server';
  const id = String(formData.get('id'));
  await admin().from('drivers').update({ commission_owed: 0 }).eq('id', id);
  revalidatePath('/dashboard/payouts');
}

export default async function PayoutsPage() {
  const { data: rows } = await admin()
    .from('drivers')
    .select('id, commission_owed, profiles(full_name, phone)')
    .order('commission_owed', { ascending: false });

  return (
    <>
      <h1>Payouts / commission</h1>
      <div className="sub">Commission owed by drivers (cash-collected fees)</div>
      {!rows?.length ? <p className="sub">No drivers.</p> : (
        <table>
          <thead><tr><th>Driver</th><th>Phone</th><th>Owed</th><th></th></tr></thead>
          <tbody>
            {rows.map((d: any) => (
              <tr key={d.id}>
                <td>{d.profiles?.full_name ?? '—'}</td>
                <td>{d.profiles?.phone ?? '—'}</td>
                <td>{(d.commission_owed ?? 0).toLocaleString()} Ks</td>
                <td>
                  {d.commission_owed > 0 ? (
                    <form action={markSettled} style={{ display: 'inline' }}>
                      <input type="hidden" name="id" value={d.id} />
                      <button className="btn" type="submit">Mark settled</button>
                    </form>
                  ) : <span className="pill ok">settled</span>}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
