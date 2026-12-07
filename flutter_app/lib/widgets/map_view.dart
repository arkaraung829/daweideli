import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../theme.dart';

class MapPoint {
  final double lat;
  final double lng;
  final Color color;
  final String label;
  const MapPoint(this.lat, this.lng, this.color, this.label);
}

/// Renders a real GoogleMap when a Maps key is configured; otherwise a
/// styled placeholder so the app is fully usable in preview mode.
class MapView extends StatelessWidget {
  final List<MapPoint> points;
  const MapView({super.key, this.points = const []});

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.googleMapsApiKey.isNotEmpty) {
      return _placeholder();
    }
    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(daweiCenterLat, daweiCenterLng),
        zoom: 13.5,
      ),
      markers: {
        for (final p in points)
          Marker(
            markerId: MarkerId(p.label),
            position: LatLng(p.lat, p.lng),
            infoWindow: InfoWindow(title: p.label),
          ),
      },
      myLocationButtonEnabled: false,
    );
  }

  Widget _placeholder() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFDCE9F7), Color(0xFFE3EEF9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const Center(
              child: Icon(Icons.map_outlined, size: 48, color: Colors.white),
            ),
            for (final p in points)
              Align(
                alignment: Alignment(
                  ((p.lng - daweiCenterLng) * 40).clamp(-0.9, 0.9),
                  ((daweiCenterLat - p.lat) * 40).clamp(-0.9, 0.9),
                ),
                child: _pin(p.color, p.label.characters.first),
              ),
          ],
        ),
      );

  Widget _pin(Color c, String letter) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle, boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ]),
        alignment: Alignment.center,
        child: Text(letter,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      );
}

const pinGreen = AppColors.success; // A
const pinRed = AppColors.danger; // B
