import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';

/// Protect /dashboard — redirect to /login if the admin session cookie is absent.
export function middleware(req: NextRequest) {
  const authed = req.cookies.get('admin_session')?.value === 'ok';
  if (!authed) {
    return NextResponse.redirect(new URL('/login', req.url));
  }
  return NextResponse.next();
}

export const config = { matcher: ['/dashboard/:path*'] };
