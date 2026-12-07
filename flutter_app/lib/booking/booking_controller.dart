import 'dart:async';

import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/foundation.dart';

/// Drives the customer booking flow: hold A/B, preview the fare, create the
/// order, and expose live status. Works live (Supabase) or in preview mode
/// (local fare calc + a simulated order lifecycle) so the UI runs without keys.
class BookingController extends ChangeNotifier {
  final _svc = SupabaseService.instance;

  GeoPoint? pickup;
  GeoPoint? dropoff;
  String? itemNote;

  DeliveryOrder? order;
  Timer? _sim;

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
    if (AppConfig.isConfigured) {
      order = await _svc.createOrder(
          pickup: pickup!, dropoff: dropoff!, itemNote: itemNote);
      notifyListeners();
      _svc.watchOrder(order!.id).listen((o) {
        order = o;
        notifyListeners();
      });
    } else {
      _simulate();
    }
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
    pickup = dropoff = null;
    itemNote = null;
    order = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sim?.cancel();
    super.dispose();
  }
}
