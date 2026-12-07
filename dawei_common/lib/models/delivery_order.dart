/// Order lifecycle — mirrors the `orders.status` CHECK in the schema.
enum OrderStatus {
  created,
  searching,
  noDriver,
  matched,
  driverArriving,
  pickedUp,
  inTransit,
  delivered,
  completed,
  cancelled,
  failed,
}

OrderStatus statusFromString(String? s) {
  switch (s) {
    case 'no_driver':
      return OrderStatus.noDriver;
    case 'driver_arriving':
      return OrderStatus.driverArriving;
    case 'picked_up':
      return OrderStatus.pickedUp;
    case 'in_transit':
      return OrderStatus.inTransit;
    default:
      return OrderStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => OrderStatus.created,
      );
  }
}

/// A single point (pickup A or drop-off B).
class GeoPoint {
  final double lat;
  final double lng;
  final String? label;
  final String? phone;
  final String? note;
  const GeoPoint(this.lat, this.lng, {this.label, this.phone, this.note});
}

/// A delivery order (A -> B). Delivery fee only; no item-price collection.
class DeliveryOrder {
  final int id;
  final String customerId;
  final String? driverId;
  final GeoPoint pickup;
  final GeoPoint dropoff;
  final String? itemNote;
  final double distanceKm;
  final int deliveryFee; // kyats
  final String feePayment; // cash | kbzpay | wave
  final int tip;
  final OrderStatus status;
  final String? pickupProofUrl;
  final String? dropoffProofUrl;
  final DateTime createdAt;

  const DeliveryOrder({
    required this.id,
    required this.customerId,
    required this.pickup,
    required this.dropoff,
    required this.distanceKm,
    required this.deliveryFee,
    required this.status,
    required this.createdAt,
    this.driverId,
    this.itemNote,
    this.feePayment = 'cash',
    this.tip = 0,
    this.pickupProofUrl,
    this.dropoffProofUrl,
  });

  bool get isActive => const {
        OrderStatus.searching,
        OrderStatus.matched,
        OrderStatus.driverArriving,
        OrderStatus.pickedUp,
        OrderStatus.inTransit,
      }.contains(status);

  factory DeliveryOrder.fromJson(Map<String, dynamic> j) => DeliveryOrder(
        id: j['id'] as int,
        customerId: j['customer_id'] as String,
        driverId: j['driver_id'] as String?,
        pickup: GeoPoint(
          (j['pickup_lat'] as num).toDouble(),
          (j['pickup_lng'] as num).toDouble(),
          label: j['pickup_label'] as String?,
          phone: j['pickup_phone'] as String?,
          note: j['pickup_note'] as String?,
        ),
        dropoff: GeoPoint(
          (j['dropoff_lat'] as num).toDouble(),
          (j['dropoff_lng'] as num).toDouble(),
          label: j['dropoff_label'] as String?,
          phone: j['dropoff_phone'] as String?,
          note: j['dropoff_note'] as String?,
        ),
        itemNote: j['item_note'] as String?,
        distanceKm: (j['distance_km'] as num).toDouble(),
        deliveryFee: (j['delivery_fee'] as num).toInt(),
        feePayment: (j['fee_payment'] ?? 'cash') as String,
        tip: (j['tip'] as num?)?.toInt() ?? 0,
        status: statusFromString(j['status'] as String?),
        pickupProofUrl: j['pickup_proof_url'] as String?,
        dropoffProofUrl: j['dropoff_proof_url'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}
