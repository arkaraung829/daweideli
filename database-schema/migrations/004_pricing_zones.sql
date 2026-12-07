-- 004_pricing_zones.sql
-- Admin-adjustable pricing per service area. v1 has one zone: Dawei city.
-- All money in kyats (BIGINT, smallest unit). Numbers here are research-backed defaults.

CREATE TABLE pricing_zones (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            TEXT NOT NULL,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    base_fare       BIGINT NOT NULL DEFAULT 1000,   -- minimum charge
    base_km         NUMERIC(4,1) NOT NULL DEFAULT 2.0,  -- km included in base fare
    per_km_rate     BIGINT NOT NULL DEFAULT 300,    -- per km beyond base_km
    min_fee         BIGINT NOT NULL DEFAULT 1000,
    max_fee         BIGINT NOT NULL DEFAULT 4000,
    surge_multiplier NUMERIC(3,2) NOT NULL DEFAULT 1.00,  -- 1.00 = no surge (v1)
    commission_pct  NUMERIC(4,1) NOT NULL DEFAULT 0.0,    -- 0% at launch
    -- Optional service-area bounding box (for "Dawei city only")
    area_min_lat    DOUBLE PRECISION,
    area_max_lat    DOUBLE PRECISION,
    area_min_lng    DOUBLE PRECISION,
    area_max_lng    DOUBLE PRECISION,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_pricing_zones_updated_at
    BEFORE UPDATE ON pricing_zones
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Seed the Dawei zone with research-backed defaults.
INSERT INTO pricing_zones (name, base_fare, base_km, per_km_rate, min_fee, max_fee, commission_pct)
VALUES ('Dawei City', 1000, 2.0, 300, 1000, 4000, 0.0);

-- Quote a fee for a distance using the active zone. Returns kyats (clamped).
CREATE OR REPLACE FUNCTION quote_fee(p_zone UUID, p_distance_km DOUBLE PRECISION)
RETURNS BIGINT AS $$
DECLARE
    z pricing_zones%ROWTYPE;
    fee BIGINT;
BEGIN
    SELECT * INTO z FROM pricing_zones WHERE id = p_zone;
    IF NOT FOUND THEN RAISE EXCEPTION 'zone % not found', p_zone; END IF;
    fee := z.base_fare + round(z.per_km_rate * GREATEST(0, p_distance_km - z.base_km));
    fee := GREATEST(z.min_fee, LEAST(z.max_fee, fee));
    RETURN round(fee * z.surge_multiplier);
END;
$$ LANGUAGE plpgsql STABLE;
