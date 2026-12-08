-- 012_promotions.sql — promo codes managed from the admin dashboard.
CREATE TABLE IF NOT EXISTS promo_codes (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code        TEXT UNIQUE NOT NULL,
    description TEXT,
    discount_kyat   BIGINT DEFAULT 0,   -- flat kyat off the fee
    discount_pct    NUMERIC(4,1) DEFAULT 0,
    max_uses    INT,
    used_count  INT NOT NULL DEFAULT 0,
    active      BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
ALTER TABLE promo_codes ENABLE ROW LEVEL SECURITY;  -- admin (service role) only
