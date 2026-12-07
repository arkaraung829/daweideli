import { createClient } from '@supabase/supabase-js';

/// Server-side Supabase client using the service role key (bypasses RLS).
/// NEVER import this into a client component.
export function admin() {
  return createClient(
    process.env.SUPABASE_URL!,
    process.env.SUPABASE_SERVICE_ROLE!,
    { auth: { persistSession: false } }
  );
}
