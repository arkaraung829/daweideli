-- 009_fix_rls_recursion.sql
-- Fix: orders_select referenced drivers, and drivers_self referenced orders →
-- Postgres RLS infinite recursion (42P17). Break the cycle with SECURITY DEFINER
-- helpers that read the tables bypassing RLS.

CREATE OR REPLACE FUNCTION is_online_approved_driver()
RETURNS boolean AS $$
    SELECT EXISTS (
        SELECT 1 FROM drivers
        WHERE id = auth.uid() AND is_online AND kyc_status = 'approved'
    );
$$ LANGUAGE sql STABLE SECURITY DEFINER;

CREATE OR REPLACE FUNCTION is_my_assigned_driver(p_driver uuid)
RETURNS boolean AS $$
    SELECT EXISTS (
        SELECT 1 FROM orders
        WHERE driver_id = p_driver AND customer_id = auth.uid()
    );
$$ LANGUAGE sql STABLE SECURITY DEFINER;

-- Recreate orders SELECT without a direct subquery on drivers.
DROP POLICY IF EXISTS orders_select ON orders;
CREATE POLICY orders_select ON orders FOR SELECT
    USING (
        customer_id = auth.uid()
        OR driver_id = auth.uid()
        OR is_staff()
        OR (status = 'searching' AND is_online_approved_driver())
    );

-- Recreate drivers SELECT without a direct subquery on orders.
DROP POLICY IF EXISTS drivers_self ON drivers;
CREATE POLICY drivers_self ON drivers FOR SELECT
    USING (
        id = auth.uid()
        OR is_staff()
        OR is_my_assigned_driver(id)
    );
