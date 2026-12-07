import 'dart:async';

import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/foundation.dart';

/// Drives the customer booking flow: hold A/B, preview the fare, create the
/// order, expose live status, handle no-driver timeout and cancellation.
/// Works live (Supabase) or in preview mode (simulated lifecycle).
class BookingController extends ChangeNotifier {
  final _svc = SupabaseService.instance;

  GeoPoint? pickup;
  GeoPoint? dropoff;
  String? itemNote;

  DeliveryOrder? order;
  bool noDriver = false;
  bool finding = false;

  Timer? _sim;
  Timer? _timeout;
  StreamSubscription? _orderSub;

  bool get ready => pickup != null && dropoff != null;

  double get distanceKm => ready
      ? haversineKm(pickup!.lat, pickup!.lng, dropoff!.lat, dropoff!.lng)
      : 0;

  int get fee => calcFare(distanceKm);

  void setPickup(GeoPoint p) {
    pickup = p;
    notifyListeners();
  }

  void setDropoff(GeoPoint p) {
    dropoff = p;
    notifyListeners();
  }

  /// Create the order and begin searching for a driver.
  Future<void> findDriver() async {
    if (!ready) return;
    noDriver = false;
    finding = true;
    notifyListeners();
    if (AppConfig.isConfigured) {
      order = await _svc.createOrder(
          pickup: pickup!, dropoff: dropoff!, itemNote: itemNote);
      finding = false;
      notifyListeners();
      _orderSub = _svc.watchOrder(order!.id).listen((o) {
        order = o;
        if (o.status != OrderStatus.searching) _timeout?.cancel();
        notifyListeners();
      });
      _startTimeout();
    } else {
      finding = false;
      _simulate();
    }
  }

  void _startTimeout() {
    _timeout?.cancel();
    _timeout = Timer(const Duration(seconds: AppConfig.searchTimeoutSeconds), () {
      if (order?.status == OrderStatus.searching) {
        noDriver = true;
        notifyListeners();
      }
    });
  }

  /// Cancel the current order with a reason, then clear state.
  Future<void> cancel(String reason) async {
    try {
      if (AppConfig.isConfigured && order != null && order!.isActive) {
        await _svc.cancelOrder(order!.id, reason);
      }
    } catch (e) {
      debugPrint('cancel failed: $e');
    }
    reset();
  }

  /// Retry after a no-driver timeout.
  Future<void> retry() async {
    _orderSub?.cancel();
    order = null;
    await findDriver();
  }

  /// Preview-mode: fabricate an order and walk it through the lifecycle.
  void _simulate() {
    order = DeliveryOrder(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      customerId: 'preview',
      pickup: pickup!,
      dropoff: dropoff!,
      itemNote: itemNote,
      distanceKm: distanceKm,
      deliveryFee: fee,
      status: OrderStatus.searching,
      createdAt: DateTime.now(),
    );
    notifyListeners();
    const steps = [
      OrderStatus.matched,
      OrderStatus.driverArriving,
      OrderStatus.pickedUp,
      OrderStatus.inTransit,
      OrderStatus.delivered,
    ];
    var i = 0;
    _sim = Timer.periodic(const Duration(seconds: 3), (t) {
      if (i >= steps.length) {
        t.cancel();
        return;
      }
      order = _copyWith(order!, steps[i]);
      i++;
      notifyListeners();
    });
  }

  DeliveryOrder _copyWith(DeliveryOrder o, OrderStatus s) => DeliveryOrder(
        id: o.id,
        customerId: o.customerId,
        driverId: 'preview-driver',
        pickup: o.pickup,
        dropoff: o.dropoff,
        itemNote: o.itemNote,
        distanceKm: o.distanceKm,
        deliveryFee: o.deliveryFee,
        feePayment: o.feePayment,
        status: s,
        createdAt: o.createdAt,
      );

  /// Persist the customer's rating + tip and mark the order completed.
  Future<void> rateAndComplete(int rating, {int tip = 0}) async {
    if (AppConfig.isConfigured && order != null) {
      await _svc.rateAndComplete(order!.id, rating, tip: tip);
    }
  }

  void reset() {
    _sim?.cancel();
    _timeout?.cancel();
    _orderSub?.cancel();
    pickup = dropoff = null;
    itemNote = null;
    order = null;
    noDriver = false;
    finding = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sim?.cancel();
    _timeout?.cancel();
    _orderSub?.cancel();
    super.dispose();
  }
}
