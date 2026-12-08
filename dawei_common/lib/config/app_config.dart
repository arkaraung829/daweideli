/// Central configuration. Values are injected at build time via --dart-define
/// so no secrets live in the repo. See SETUP.md for where these come from.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  /// OAuth deep-link redirect scheme (per-app so customer & driver can coexist).
  static const oauthRedirect = String.fromEnvironment('OAUTH_REDIRECT',
      defaultValue: 'daweideli://login-callback');

  /// Storage bucket for KYC + proof-of-delivery photos.
  static const proofsBucket = 'proofs';

  /// Seconds a job offer is shown to a driver before it expires.
  static const jobOfferSeconds = 15;

  /// Seconds to search for a driver before giving up (no_driver).
  static const searchTimeoutSeconds = 120;

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
