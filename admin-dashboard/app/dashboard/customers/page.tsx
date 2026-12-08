import { admin } from '@/lib/supabase';
import { revalidatePath } from 'next/cache';

export const dynamic = 'force-dynamic';

async function toggleBlock(formData: FormData) {
  'use server';
  const id = String(formData.get('id'));
  const blocked = formData.get('blocked') === 'true';
  await admin().from('profiles').update({ is_blocked: !blocked }).eq('id', id);
  revalidatePath('/dashboard/customers');
}

export default async function CustomersPage() {
  const { data: rows } = await admin()
    .from('profiles')
    .select('id, full_name, phone, email, is_blocked, created_at')
    .eq('role', 'customer')
    .order('created_at', { ascending: false });

  return (
    <>
      <h1>Customers</h1>
      <div className="sub">{rows?.length ?? 0} customers</div>
      {!rows?.length ? <p className="sub">No customers yet.</p> : (
        <table>
          <thead><tr><th>Name</th><th>Phone</th><th>Email</th><th>Status</th><th></th></tr></thead>
          <tbody>
            {rows.map((c) => (
              <tr key={c.id}>
                <td>{c.full_name}</td>
                <td>{c.phone ?? '—'}</td>
                <td>{c.email ?? '—'}</td>
                <td>{c.is_blocked
                  ? <span className="pill danger">blocked</span>
                  : <span className="pill ok">active</span>}</td>
                <td>
                  <form action={toggleBlock} style={{ display: 'inline' }}>
                    <input type="hidden" name="id" value={c.id} />
                    <input type="hidden" name="blocked" value={String(c.is_blocked)} />
                    <button className={`btn ${c.is_blocked ? '' : 'red'}`} type="submit">
                      {c.is_blocked ? 'Unblock' : 'Block'}
                    </button>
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
