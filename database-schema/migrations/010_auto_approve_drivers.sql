-- 010_auto_approve_drivers.sql
-- Pilot policy: drivers are auto-approved on registration (founder knows them).
-- Admin can still suspend/reject later from the dashboard.

ALTER TABLE drivers ALTER COLUMN kyc_status SET DEFAULT 'approved';

-- Promote the current user to a driver and create their (auto-approved) row.
CREATE OR REPLACE FUNCTION register_driver(
    p_plate TEXT,
    p_vehicle TEXT DEFAULT 'motorbike'
) RETURNS void AS $$
BEGIN
    UPDATE profiles SET role = 'driver' WHERE id = auth.uid();
    INSERT INTO drivers (id, vehicle_type, plate_no, kyc_status)
    VALUES (auth.uid(), COALESCE(p_vehicle, 'motorbike'), p_plate, 'approved')
    ON CONFLICT (id) DO UPDATE
        SET plate_no = EXCLUDED.plate_no, kyc_status = 'approved';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
