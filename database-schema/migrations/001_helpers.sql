-- 001_helpers.sql
-- Shared helper functions used across DaweiDeli migrations.

-- Auto-update an updated_at column on row update.
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Straight-line (haversine) distance in kilometres between two lat/lng points.
-- Good enough for city-level fare calculation in v1 (no routing API needed).
CREATE OR REPLACE FUNCTION haversine_km(
    lat1 DOUBLE PRECISION, lng1 DOUBLE PRECISION,
    lat2 DOUBLE PRECISION, lng2 DOUBLE PRECISION
) RETURNS DOUBLE PRECISION AS $$
DECLARE
    r CONSTANT DOUBLE PRECISION := 6371; -- earth radius km
    dlat DOUBLE PRECISION := radians(lat2 - lat1);
    dlng DOUBLE PRECISION := radians(lng2 - lng1);
    a DOUBLE PRECISION;
BEGIN
    a := sin(dlat/2)^2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(dlng/2)^2;
    RETURN r * 2 * asin(least(1, sqrt(a)));
END;
$$ LANGUAGE plpgsql IMMUTABLE;
