-- 005_orders.sql
-- The delivery order (A -> B). Delivery fee only; the app never collects item prices.

CREATE TABLE orders (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- human-friendly #
    customer_id   UUID NOT NULL REFERENCES profiles(id),
    driver_id     UUID REFERENCES drivers(id),
    zone_id       UUID NOT NULL REFERENCES pricing_zones(id),

    -- Pickup (A)
    pickup_lat    DOUBLE PRECISION NOT NULL,
    pickup_lng    DOUBLE PRECISION NOT NULL,
    pickup_label  TEXT,            -- landmark / typed name
    pickup_phone  TEXT,
    pickup_note   TEXT,            -- "red gate", "call on arrival"

    -- Drop-off (B)
    dropoff_lat   DOUBLE PRECISION NOT NULL,
    dropoff_lng   DOUBLE PRECISION NOT NULL,
    dropoff_label TEXT,
    dropoff_phone TEXT,
    dropoff_note  TEXT,

    item_note     TEXT,            -- what's being sent (free text)
    distance_km   NUMERIC(6,2) NOT NULL,
    delivery_fee  BIGINT NOT NULL,                         -- kyats
    fee_payment   TEXT NOT NULL DEFAULT 'cash'
                  CHECK (fee_payment IN ('cash', 'kbzpay', 'wave')),  -- cash primary (v1)
    commission    BIGINT NOT NULL DEFAULT 0,               -- platform cut on this order
    tip           BIGINT NOT NULL DEFAULT 0,

    status        TEXT NOT NULL DEFAULT 'searching'
                  CHECK (status IN ('created','searching','no_driver','matched',
                                    'driver_arriving','picked_up','in_transit',
                                    'delivered','completed','cancelled','failed')),
    cancel_reason TEXT,
    pickup_proof_url  TEXT,
    dropoff_proof_url TEXT,

    customer_rating  INT CHECK (customer_rating BETWEEN 1 AND 5),  -- customer rates driver
    driver_rating    INT CHECK (driver_rating BETWEEN 1 AND 5),    -- driver rates customer

    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    matched_at    TIMESTAMPTZ,
    delivered_at  TIMESTAMPTZ,
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_orders_customer ON orders(customer_id, created_at DESC);
CREATE INDEX idx_orders_driver ON orders(driver_id, created_at DESC);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_active ON orders(status)
    WHERE status IN ('searching','matched','driver_arriving','picked_up','in_transit');

CREATE TRIGGER trg_orders_updated_at
    BEFORE UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Append-only audit trail of every status change (offline-friendly, dispute-proof).
CREATE TABLE status_events (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id   BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    status     TEXT NOT NULL,
    actor_id   UUID REFERENCES profiles(id),
    lat        DOUBLE PRECISION,
    lng        DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_status_events_order ON status_events(order_id, created_at);
