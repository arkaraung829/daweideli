-- 002_profiles.sql
-- User profiles extending Supabase auth.users. One row per person (customer / driver / admin).
-- Auth is Google sign-in; phone is collected once after first sign-in (drivers call it).

CREATE TABLE profiles (
    id          UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    role        TEXT NOT NULL DEFAULT 'customer'
                CHECK (role IN ('customer', 'driver', 'admin', 'dispatcher', 'support')),
    full_name   TEXT NOT NULL,
    email       TEXT,
    phone       TEXT,                       -- required for deliveries; set after sign-in
    avatar_url  TEXT,
    locale      TEXT DEFAULT 'my',          -- 'my' (Burmese) default, 'en'
    fcm_token   TEXT,                       -- Firebase Cloud Messaging push token
    rating      NUMERIC(2,1) DEFAULT 5.0,   -- avg received rating
    rating_count INT DEFAULT 0,
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    is_blocked  BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_profiles_role ON profiles(role);
CREATE INDEX idx_profiles_phone ON profiles(phone);

CREATE TRIGGER trg_profiles_updated_at
    BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Auto-create a profile when a new auth user signs up (Google).
-- raw_user_meta_data carries full_name/email/avatar_url from the OAuth provider.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, role, full_name, email, avatar_url)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data ->> 'role', 'customer'),
        COALESCE(NEW.raw_user_meta_data ->> 'full_name',
                 NEW.raw_user_meta_data ->> 'name',
                 COALESCE(NEW.email, 'User')),
        NEW.email,
        COALESCE(NEW.raw_user_meta_data ->> 'avatar_url',
                 NEW.raw_user_meta_data ->> 'picture')
    );
    RETURN NEW;
EXCEPTION WHEN OTHERS THEN
    RAISE LOG 'handle_new_user failed for %: %', NEW.id, SQLERRM;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
