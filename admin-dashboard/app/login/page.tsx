import { redirect } from 'next/navigation';
import { cookies } from 'next/headers';

async function login(formData: FormData) {
  'use server';
  const pw = String(formData.get('password') ?? '');
  if (pw && pw === process.env.ADMIN_PASSWORD) {
    (await cookies()).set('admin_session', 'ok', {
      httpOnly: true,
      sameSite: 'lax',
      path: '/',
      maxAge: 60 * 60 * 12,
    });
    redirect('/dashboard');
  }
  redirect('/login?e=1');
}

export default async function LoginPage({
  searchParams,
}: {
  searchParams: Promise<{ e?: string }>;
}) {
  const { e } = await searchParams;
  return (
    <div className="login">
      <form className="box" action={login}>
        <div style={{ fontSize: 20, fontWeight: 800, color: '#1976D2' }}>
          📦 DaweiDeli Admin
        </div>
        <input name="password" type="password" placeholder="Password" autoFocus />
        {e && (
          <div style={{ color: '#E5484D', fontSize: 13 }}>Wrong password</div>
        )}
        <button className="btn" type="submit">Sign in</button>
        <div style={{ color: '#5a6b82', fontSize: 11, marginTop: 8 }}>
          Staff access only
        </div>
      </form>
    </div>
  );
}
