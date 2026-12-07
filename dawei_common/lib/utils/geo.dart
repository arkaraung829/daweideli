import 'dart:math';

/// Straight-line distance (km) — mirrors the SQL `haversine_km` used for fares.
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  final dLat = _rad(lat2 - lat1);
  final dLng = _rad(lng2 - lng1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_rad(lat1)) * cos(_rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
  return r * 2 * asin(min(1.0, sqrt(a)));
}

double _rad(double d) => d * pi / 180.0;

/// Fare parameters — mirrors the seeded Dawei `pricing_zones` row.
/// Used client-side for an instant preview; the server is the source of truth.
class FareParams {
  final int baseFare;
  final double baseKm;
  final int perKmRate;
  final int minFee;
  final int maxFee;
  final double surge;
  const FareParams({
    this.baseFare = 1000,
    this.baseKm = 2.0,
    this.perKmRate = 300,
    this.minFee = 1000,
    this.maxFee = 4000,
    this.surge = 1.0,
  });
}

/// Compute a fare (kyats) for a distance, matching the SQL `quote_fee` logic.
int calcFare(double distanceKm, [FareParams p = const FareParams()]) {
  var fee = p.baseFare + (p.perKmRate * max(0.0, distanceKm - p.baseKm)).round();
  fee = fee.clamp(p.minFee, p.maxFee);
  return (fee * p.surge).round();
}
