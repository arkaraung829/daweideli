import 'package:geocoding/geocoding.dart';

import 'places_store.dart';

/// Free address search/labelling via the OS geocoder (no API key / billing).
class GeocodeService {
  GeocodeService._();
  static final GeocodeService instance = GeocodeService._();

  /// Forward-geocode a typed query to a place (biased to Dawei, Myanmar).
  Future<SavedPlace?> search(String query) async {
    try {
      final locs = await locationFromAddress('$query, Dawei, Myanmar');
      if (locs.isEmpty) return null;
      final l = locs.first;
      return SavedPlace(query, l.latitude, l.longitude);
    } catch (_) {
      return null;
    }
  }

  /// Reverse-geocode coordinates to a short human label.
  Future<String> label(double lat, double lng) async {
    try {
      final marks = await placemarkFromCoordinates(lat, lng);
      if (marks.isEmpty) return 'Dropped pin';
      final m = marks.first;
      return [m.name, m.street, m.subLocality, m.locality]
          .where((e) => e != null && e.trim().isNotEmpty)
          .take(2)
          .join(', ');
    } catch (_) {
      return 'Dropped pin';
    }
  }
}
