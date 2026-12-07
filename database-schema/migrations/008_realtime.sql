-- 008_realtime.sql
-- Enable Supabase Realtime so the customer app sees live order status + the
-- driver's moving location, and the driver app sees new job offers instantly.

ALTER PUBLICATION supabase_realtime ADD TABLE orders;
ALTER PUBLICATION supabase_realtime ADD TABLE status_events;
ALTER PUBLICATION supabase_realtime ADD TABLE drivers;   -- live location updates

-- Send full row on update so clients get the changed location/status without a refetch.
ALTER TABLE orders  REPLICA IDENTITY FULL;
ALTER TABLE drivers REPLICA IDENTITY FULL;
