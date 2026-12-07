-- 006_functions.sql
-- Atomic order lifecycle functions. All run SECURITY DEFINER with explicit checks.

-- Create an order: quote the fee from the active zone, insert, log the first event.
CREATE OR REPLACE FUNCTION create_order(
    p_pickup_lat DOUBLE PRECISION, p_pickup_lng DOUBLE PRECISION,
    p_pickup_label TEXT, p_pickup_phone TEXT, p_pickup_note TEXT,
    p_dropoff_lat DOUBLE PRECISION, p_dropoff_lng DOUBLE PRECISION,
    p_dropoff_label TEXT, p_dropoff_phone TEXT, p_dropoff_note TEXT,
    p_item_note TEXT, p_fee_payment TEXT DEFAULT 'cash'
) RETURNS orders AS $$
DECLARE
    v_zone pricing_zones%ROWTYPE;
    v_dist DOUBLE PRECISION;
    v_fee BIGINT;
    v_order orders;
BEGIN
    SELECT * INTO v_zone FROM pricing_zones WHERE is_active LIMIT 1;
    IF NOT FOUND THEN RAISE EXCEPTION 'no active pricing zone'; END IF;

    v_dist := haversine_km(p_pickup_lat, p_pickup_lng, p_dropoff_lat, p_dropoff_lng);
    v_fee  := quote_fee(v_zone.id, v_dist);

    INSERT INTO orders (
        customer_id, zone_id,
        pickup_lat, pickup_lng, pickup_label, pickup_phone, pickup_note,
        dropoff_lat, dropoff_lng, dropoff_label, dropoff_phone, dropoff_note,
        item_note, distance_km, delivery_fee, fee_payment, status
    ) VALUES (
        auth.uid(), v_zone.id,
        p_pickup_lat, p_pickup_lng, p_pickup_label, p_pickup_phone, p_pickup_note,
        p_dropoff_lat, p_dropoff_lng, p_dropoff_label, p_dropoff_phone, p_dropoff_note,
        p_item_note, round(v_dist::numeric, 2), v_fee, COALESCE(p_fee_payment,'cash'), 'searching'
    ) RETURNING * INTO v_order;

    INSERT INTO status_events(order_id, status, actor_id, lat, lng)
    VALUES (v_order.id, 'searching', auth.uid(), p_pickup_lat, p_pickup_lng);
    RETURN v_order;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Driver accepts an order (only if still searching). First-come wins via row lock.
CREATE OR REPLACE FUNCTION accept_order(p_order_id BIGINT)
RETURNS orders AS $$
DECLARE v_order orders;
BEGIN
    SELECT * INTO v_order FROM orders WHERE id = p_order_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'order not found'; END IF;
    IF v_order.status <> 'searching' THEN
        RAISE EXCEPTION 'order no longer available';
    END IF;
    UPDATE orders SET status='matched', driver_id=auth.uid(), matched_at=now()
        WHERE id=p_order_id RETURNING * INTO v_order;
    INSERT INTO status_events(order_id, status, actor_id) VALUES (p_order_id,'matched',auth.uid());
    RETURN v_order;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Advance status through the lifecycle (driver action), optionally attaching proof/location.
CREATE OR REPLACE FUNCTION advance_order_status(
    p_order_id BIGINT, p_status TEXT,
    p_proof_url TEXT DEFAULT NULL,
    p_lat DOUBLE PRECISION DEFAULT NULL, p_lng DOUBLE PRECISION DEFAULT NULL
) RETURNS orders AS $$
DECLARE
    v_order orders;
    v_zone  pricing_zones%ROWTYPE;
    v_comm  BIGINT;
BEGIN
    SELECT * INTO v_order FROM orders WHERE id=p_order_id FOR UPDATE;
    IF v_order.driver_id <> auth.uid() THEN RAISE EXCEPTION 'not your order'; END IF;
    IF p_status NOT IN ('driver_arriving','picked_up','in_transit','delivered','failed') THEN
        RAISE EXCEPTION 'invalid status %', p_status;
    END IF;

    UPDATE orders SET
        status = p_status,
        pickup_proof_url  = CASE WHEN p_status='picked_up'  THEN COALESCE(p_proof_url,pickup_proof_url)  ELSE pickup_proof_url END,
        dropoff_proof_url = CASE WHEN p_status='delivered'  THEN COALESCE(p_proof_url,dropoff_proof_url) ELSE dropoff_proof_url END,
        delivered_at      = CASE WHEN p_status='delivered'  THEN now() ELSE delivered_at END
        WHERE id=p_order_id RETURNING * INTO v_order;

    INSERT INTO status_events(order_id,status,actor_id,lat,lng)
    VALUES (p_order_id,p_status,auth.uid(),p_lat,p_lng);

    -- On delivery, accrue commission owed (only when fee paid in cash to the driver).
    IF p_status='delivered' AND v_order.fee_payment='cash' THEN
        SELECT * INTO v_zone FROM pricing_zones WHERE id=v_order.zone_id;
        v_comm := round(v_order.delivery_fee * v_zone.commission_pct / 100.0);
        UPDATE orders SET commission=v_comm WHERE id=p_order_id;
        UPDATE drivers SET commission_owed = commission_owed + v_comm WHERE id=auth.uid();
    END IF;
    RETURN v_order;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Cancel an order (customer before pickup, or driver).
CREATE OR REPLACE FUNCTION cancel_order(p_order_id BIGINT, p_reason TEXT)
RETURNS orders AS $$
DECLARE v_order orders;
BEGIN
    SELECT * INTO v_order FROM orders WHERE id=p_order_id FOR UPDATE;
    IF v_order.customer_id <> auth.uid() AND v_order.driver_id <> auth.uid() THEN
        RAISE EXCEPTION 'not your order';
    END IF;
    IF v_order.status IN ('delivered','completed','cancelled') THEN
        RAISE EXCEPTION 'cannot cancel a %', v_order.status;
    END IF;
    UPDATE orders SET status='cancelled', cancel_reason=p_reason
        WHERE id=p_order_id RETURNING * INTO v_order;
    INSERT INTO status_events(order_id,status,actor_id) VALUES (p_order_id,'cancelled',auth.uid());
    RETURN v_order;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Customer confirms + rates the driver; finalises the order.
CREATE OR REPLACE FUNCTION rate_and_complete(p_order_id BIGINT, p_rating INT, p_tip BIGINT DEFAULT 0)
RETURNS orders AS $$
DECLARE v_order orders;
BEGIN
    SELECT * INTO v_order FROM orders WHERE id=p_order_id FOR UPDATE;
    IF v_order.customer_id <> auth.uid() THEN RAISE EXCEPTION 'not your order'; END IF;
    UPDATE orders SET status='completed', customer_rating=p_rating, tip=COALESCE(p_tip,0)
        WHERE id=p_order_id RETURNING * INTO v_order;
    INSERT INTO status_events(order_id,status,actor_id) VALUES (p_order_id,'completed',auth.uid());
    -- roll the driver's average rating
    UPDATE profiles p SET
        rating = round(((p.rating * p.rating_count) + p_rating)::numeric / (p.rating_count + 1), 1),
        rating_count = p.rating_count + 1
        WHERE p.id = v_order.driver_id;
    RETURN v_order;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
