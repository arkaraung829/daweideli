-- 003_drivers.sql
-- Driver-specific data. One row per driver profile. KYC + live location + commission ledger.

CREATE TABLE drivers (
    id            UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
    vehicle_type  TEXT NOT NULL DEFAULT 'motorbike'
                  CHECK (vehicle_type IN ('motorbike')),   -- v1 motorbike only
    plate_no      TEXT,
    -- KYC
    kyc_status    TEXT NOT NULL DEFAULT 'pending'
                  CHECK (kyc_status IN ('pending', 'approved', 'rejected')),
    kyc_reject_reason TEXT,
    nrc_photo_url     TEXT,
    selfie_photo_url  TEXT,
    license_photo_url TEXT,                                 -- driving license (regulation)
    -- Availability + live location
    is_online     BOOLEAN NOT NULL DEFAULT FALSE,
    current_lat   DOUBLE PRECISION,
    current_lng   DOUBLE PRECISION,
    last_seen     TIMESTAMPTZ,
    -- Money
    commission_owed BIGINT NOT NULL DEFAULT 0,              -- kyats owed to platform (cash fees)
    payout_method   TEXT,                                   -- e.g. 'kbzpay' (for v2)
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_drivers_online ON drivers(is_online) WHERE is_online = TRUE;
CREATE INDEX idx_drivers_kyc ON drivers(kyc_status);
-- Geo lookup for matching (simple; upgrade to PostGIS/earthdistance later if needed)
CREATE INDEX idx_drivers_location ON drivers(current_lat, current_lng);

CREATE TRIGGER trg_drivers_updated_at
    BEFORE UPDATE ON drivers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
