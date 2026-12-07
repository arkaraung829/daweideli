-- 011_push_trigger.sql
-- Send an FCM push (via the `notify` edge function) when an order's status
-- changes to matched / delivered → notifies the customer.
-- The shared secret is read from a locked table (populated out-of-band, never
-- committed), so this migration carries no secret.

CREATE EXTENSION IF NOT EXISTS pg_net;

CREATE TABLE IF NOT EXISTS app_secrets (key TEXT PRIMARY KEY, value TEXT);
ALTER TABLE app_secrets ENABLE ROW LEVEL SECURITY;  -- no policies = no client access

CREATE OR REPLACE FUNCTION notify_order_status()
RETURNS TRIGGER AS $$
DECLARE
    tok TEXT; ttl TEXT; bdy TEXT; sec TEXT;
BEGIN
    IF NEW.status IS NOT DISTINCT FROM OLD.status THEN RETURN NEW; END IF;

    IF NEW.status = 'matched' THEN
        ttl := 'Driver found 🏍'; bdy := 'A rider is on the way to pick up.';
    ELSIF NEW.status = 'delivered' THEN
        ttl := 'Delivered ✅'; bdy := 'Your delivery is complete — please rate.';
    ELSE
        RETURN NEW;
    END IF;

    SELECT fcm_token INTO tok FROM profiles WHERE id = NEW.customer_id;
    IF tok IS NULL THEN RETURN NEW; END IF;

    SELECT value INTO sec FROM app_secrets WHERE key = 'fn_secret';

    PERFORM net.http_post(
        url := 'https://yughlparibupwgrsfvga.supabase.co/functions/v1/notify',
        headers := jsonb_build_object(
            'Content-Type', 'application/json',
            'x-fn-secret', COALESCE(sec, '')
        ),
        body := jsonb_build_object('token', tok, 'title', ttl, 'body', bdy)
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_notify_order ON orders;
CREATE TRIGGER trg_notify_order
    AFTER UPDATE OF status ON orders
    FOR EACH ROW EXECUTE FUNCTION notify_order_status();
