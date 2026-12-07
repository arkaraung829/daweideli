-- 007_rls.sql
-- Row Level Security. Lock down direct table access; mutations go through the
-- SECURITY DEFINER functions in 006. Helper to check the caller's role.

CREATE OR REPLACE FUNCTION is_staff()
RETURNS BOOLEAN AS $$
    SELECT EXISTS (
        SELECT 1 FROM profiles
        WHERE id = auth.uid() AND role IN ('admin','dispatcher','support')
    );
$$ LANGUAGE sql STABLE SECURITY DEFINER;

ALTER TABLE profiles      ENABLE ROW LEVEL SECURITY;
ALTER TABLE drivers       ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders        ENABLE ROW LEVEL SECURITY;
ALTER TABLE status_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE pricing_zones ENABLE ROW LEVEL SECURITY;

-- PROFILES: you see/update your own; staff see all.
CREATE POLICY profiles_self_select ON profiles FOR SELECT
    USING (id = auth.uid() OR is_staff());
CREATE POLICY profiles_self_update ON profiles FOR UPDATE
    USING (id = auth.uid()) WITH CHECK (id = auth.uid());

-- DRIVERS: a driver sees/edits their own row; customers can read basic driver info
-- of the driver assigned to one of their orders; staff see all.
CREATE POLICY drivers_self ON drivers FOR SELECT
    USING (id = auth.uid() OR is_staff()
           OR EXISTS (SELECT 1 FROM orders o WHERE o.driver_id = drivers.id AND o.customer_id = auth.uid()));
CREATE POLICY drivers_self_update ON drivers FOR UPDATE
    USING (id = auth.uid()) WITH CHECK (id = auth.uid());
CREATE POLICY drivers_self_insert ON drivers FOR INSERT
    WITH CHECK (id = auth.uid());

-- ORDERS: customer sees their own; assigned driver sees theirs; online drivers see
-- searching orders (to accept); staff see all. No direct writes (use functions).
CREATE POLICY orders_select ON orders FOR SELECT
    USING (customer_id = auth.uid()
           OR driver_id = auth.uid()
           OR is_staff()
           OR (status = 'searching'
               AND EXISTS (SELECT 1 FROM drivers d
                           WHERE d.id = auth.uid() AND d.is_online AND d.kyc_status='approved')));

-- STATUS EVENTS: readable by the order's parties + staff.
CREATE POLICY status_events_select ON status_events FOR SELECT
    USING (EXISTS (SELECT 1 FROM orders o WHERE o.id = status_events.order_id
                   AND (o.customer_id = auth.uid() OR o.driver_id = auth.uid() OR is_staff())));

-- PRICING: anyone authenticated can read (needed to show fares); only staff write.
CREATE POLICY pricing_read ON pricing_zones FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY pricing_staff_write ON pricing_zones FOR ALL
    USING (is_staff()) WITH CHECK (is_staff());
