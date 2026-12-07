import { admin } from '@/lib/supabase';
import { revalidatePath } from 'next/cache';

export const dynamic = 'force-dynamic';

async function setKyc(formData: FormData) {
  'use server';
  const id = String(formData.get('id'));
  const status = String(formData.get('status'));
  await admin().from('drivers').update({ kyc_status: status }).eq('id', id);
  revalidatePath('/dashboard/drivers');
}

export default async function DriversPage() {
  const db = admin();
  const { data: drivers } = await db
    .from('drivers')
    .select('id, plate_no, kyc_status, is_online, commission_owed, profiles(full_name, phone)')
    .order('created_at', { ascending: false });

  return (
    <>
      <h1>Drivers & KYC</h1>
      <div className="sub">{drivers?.length ?? 0} drivers</div>
      {!drivers?.length ? (
        <p className="sub">No drivers yet.</p>
      ) : (
        <table>
          <thead>
            <tr><th>Name</th><th>Phone</th><th>Plate</th><th>KYC</th><th>Online</th><th>Action</th></tr>
          </thead>
          <tbody>
            {drivers.map((d: any) => (
              <tr key={d.id}>
                <td>{d.profiles?.full_name ?? '—'}</td>
                <td>{d.profiles?.phone ?? '—'}</td>
                <td>{d.plate_no ?? '—'}</td>
                <td>
                  <span className={`pill ${d.kyc_status === 'approved' ? 'ok' : d.kyc_status === 'rejected' ? 'danger' : 'pend'}`}>
                    {d.kyc_status}
                  </span>
                </td>
                <td>{d.is_online ? '🟢' : '⚪️'}</td>
                <td>
                  {d.kyc_status !== 'approved' && (
                    <form action={setKyc} style={{ display: 'inline' }}>
                      <input type="hidden" name="id" value={d.id} />
                      <input type="hidden" name="status" value="approved" />
                      <button className="btn" type="submit">Approve</button>
                    </form>
                  )}{' '}
                  {d.kyc_status !== 'rejected' && (
                    <form action={setKyc} style={{ display: 'inline' }}>
                      <input type="hidden" name="id" value={d.id} />
                      <input type="hidden" name="status" value="rejected" />
                      <button className="btn red" type="submit">Reject</button>
                    </form>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
