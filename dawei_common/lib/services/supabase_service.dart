import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../models/delivery_order.dart';
import '../models/driver.dart';
import '../models/user_profile.dart';

/// Thin wrapper over Supabase: auth, profile, and the order/driver RPCs defined
/// in database-schema/migrations/006_functions.sql. Singleton.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get _c => Supabase.instance.client;

  static Future<void> init() async {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  // ---- Auth ---------------------------------------------------------------
  User? get currentUser => _c.auth.currentUser;
  Stream<AuthState> get authChanges => _c.auth.onAuthStateChange;

  static const oauthRedirect = 'daweideli://login-callback';

  Future<void> signInWithGoogle() => _c.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: oauthRedirect,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );

  Future<void> signOut() => _c.auth.signOut();

  // ---- Profile ------------------------------------------------------------
  Future<UserProfile?> myProfile() async {
    final uid = currentUser?.id;
    if (uid == null) return null;
    final row =
        await _c.from('profiles').select().eq('id', uid).maybeSingle();
    return row == null ? null : UserProfile.fromJson(row);
  }

  Future<void> saveFcmToken(String token) async {
    final uid = currentUser?.id;
    if (uid == null) return;
    await _c.from('profiles').update({'fcm_token': token}).eq('id', uid);
  }

  Future<void> savePhone(String phone) async {
    await _c.from('profiles').update({'phone': phone}).eq('id', currentUser!.id);
  }

  // ---- Customer: orders ---------------------------------------------------
  Future<DeliveryOrder> createOrder({
    required GeoPoint pickup,
    required GeoPoint dropoff,
    String? itemNote,
    String feePayment = 'cash',
  }) async {
    final row = await _c.rpc('create_order', params: {
      'p_pickup_lat': pickup.lat,
      'p_pickup_lng': pickup.lng,
      'p_pickup_label': pickup.label,
      'p_pickup_phone': pickup.phone,
      'p_pickup_note': pickup.note,
      'p_dropoff_lat': dropoff.lat,
      'p_dropoff_lng': dropoff.lng,
      'p_dropoff_label': dropoff.label,
      'p_dropoff_phone': dropoff.phone,
      'p_dropoff_note': dropoff.note,
      'p_item_note': itemNote,
      'p_fee_payment': feePayment,
    });
    return DeliveryOrder.fromJson(Map<String, dynamic>.from(row));
  }

  /// Quote a fare without creating an order (preview on the price screen).
  Future<int> quoteFee(String zoneId, double distanceKm) async {
    final res = await _c.rpc('quote_fee',
        params: {'p_zone': zoneId, 'p_distance_km': distanceKm});
    return (res as num).toInt();
  }

  Future<void> cancelOrder(int orderId, String reason) =>
      _c.rpc('cancel_order', params: {'p_order_id': orderId, 'p_reason': reason});

  Future<void> rateAndComplete(int orderId, int rating, {int tip = 0}) =>
      _c.rpc('rate_and_complete',
          params: {'p_order_id': orderId, 'p_rating': rating, 'p_tip': tip});

  Future<List<DeliveryOrder>> myOrders() async {
    final rows = await _c
        .from('orders')
        .select()
        .eq('customer_id', currentUser!.id)
        .order('created_at', ascending: false);
    return rows.map<DeliveryOrder>((r) => DeliveryOrder.fromJson(r)).toList();
  }

  /// Live updates for one order (status + driver assignment).
  Stream<DeliveryOrder> watchOrder(int orderId) => _c
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('id', orderId)
      .map((rows) => DeliveryOrder.fromJson(rows.first));

  // ---- Driver -------------------------------------------------------------
  /// Promote the current user to an (auto-approved) driver.
  Future<void> registerDriver(String plate) =>
      _c.rpc('register_driver', params: {'p_plate': plate});

  /// Look up a driver's phone (for the customer's call button).
  Future<String?> driverPhone(String driverId) async {
    final row = await _c.from('profiles').select('phone').eq('id', driverId).maybeSingle();
    return row?['phone'] as String?;
  }

  Future<Driver?> myDriver() async {
    final row = await _c
        .from('drivers')
        .select()
        .eq('id', currentUser!.id)
        .maybeSingle();
    return row == null ? null : Driver.fromJson(row);
  }

  Future<void> setOnline(bool online) =>
      _c.from('drivers').update({'is_online': online}).eq('id', currentUser!.id);

  Future<void> updateLocation(double lat, double lng) =>
      _c.from('drivers').update({
        'current_lat': lat,
        'current_lng': lng,
        'last_seen': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', currentUser!.id);

  /// Live earnings summary for the current driver (today/week + commission).
  Future<Map<String, int>> driverEarnings() async {
    final uid = currentUser!.id;
    final rows = await _c
        .from('orders')
        .select('delivery_fee, created_at')
        .eq('driver_id', uid)
        .inFilter('status', ['delivered', 'completed']);
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final weekAgo = now.subtract(const Duration(days: 7));
    int todayFees = 0, weekFees = 0, todayJobs = 0, weekJobs = 0;
    for (final r in rows) {
      final fee = (r['delivery_fee'] as num).toInt();
      final at = DateTime.parse(r['created_at'] as String).toLocal();
      if (at.isAfter(startOfDay)) { todayFees += fee; todayJobs++; }
      if (at.isAfter(weekAgo)) { weekFees += fee; weekJobs++; }
    }
    final d = await myDriver();
    return {
      'todayFees': todayFees, 'todayJobs': todayJobs,
      'weekFees': weekFees, 'weekJobs': weekJobs,
      'commissionOwed': d?.commissionOwed ?? 0,
    };
  }

  Future<void> acceptOrder(int orderId) =>
      _c.rpc('accept_order', params: {'p_order_id': orderId});

  Future<void> advanceStatus(int orderId, String status,
          {String? proofUrl, double? lat, double? lng}) =>
      _c.rpc('advance_order_status', params: {
        'p_order_id': orderId,
        'p_status': status,
        'p_proof_url': proofUrl,
        'p_lat': lat,
        'p_lng': lng,
      });

  /// Available jobs for an online driver (RLS exposes `searching` orders).
  Stream<List<DeliveryOrder>> watchAvailableJobs() => _c
      .from('orders')
      .stream(primaryKey: ['id'])
      .eq('status', 'searching')
      .map((rows) => rows.map((r) => DeliveryOrder.fromJson(r)).toList());

  /// Live driver row (location updates) for the customer's tracking map.
  Stream<Driver> watchDriver(String driverId) => _c
      .from('drivers')
      .stream(primaryKey: ['id'])
      .eq('id', driverId)
      .map((rows) => Driver.fromJson(rows.first));

  // ---- Storage ------------------------------------------------------------
  Future<String> uploadProof(String path, Uint8List bytes) async {
    await _c.storage.from(AppConfig.proofsBucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _c.storage.from(AppConfig.proofsBucket).getPublicUrl(path);
  }
}
