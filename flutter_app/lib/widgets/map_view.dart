import 'dart:async';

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

/// Renders a real GoogleMap when a Maps key is configured; otherwise a styled
/// placeholder. Colours pins (green pickup / red drop-off / blue driver),
/// draws a route line A→B, and auto-fits the camera to show all points.
class MapView extends StatefulWidget {
  final List<MapPoint> points;
  const MapView({super.key, this.points = const []});
  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  GoogleMapController? _ctrl;

  double _hue(Color c) {
    if (c == AppColors.success) return BitmapDescriptor.hueGreen;
    if (c == AppColors.danger) return BitmapDescriptor.hueRed;
    return BitmapDescriptor.hueAzure; // driver / other
  }

  Set<Marker> get _markers => {
        for (final p in widget.points)
          Marker(
            markerId: MarkerId(p.label),
            position: LatLng(p.lat, p.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(_hue(p.color)),
            infoWindow: InfoWindow(title: p.label),
          ),
      };

  Set<Polyline> get _lines {
    MapPoint? a, b;
    for (final p in widget.points) {
      if (p.label == 'A') a = p;
      if (p.label == 'B') b = p;
    }
    if (a == null || b == null) return {};
    return {
      Polyline(
        polylineId: const PolylineId('route'),
        color: AppColors.primary,
        width: 4,
        points: [LatLng(a.lat, a.lng), LatLng(b.lat, b.lng)],
      ),
    };
  }

  @override
  void didUpdateWidget(MapView old) {
    super.didUpdateWidget(old);
    if (widget.points.length != old.points.length) _fit();
  }

  Future<void> _fit() async {
    final ctrl = _ctrl;
    if (ctrl == null || widget.points.isEmpty) return;
    await Future.delayed(const Duration(milliseconds: 250));
    if (widget.points.length == 1) {
      final p = widget.points.first;
      ctrl.animateCamera(CameraUpdate.newLatLngZoom(LatLng(p.lat, p.lng), 15));
      return;
    }
    final lats = widget.points.map((p) => p.lat);
    final lngs = widget.points.map((p) => p.lng);
    final bounds = LatLngBounds(
      southwest: LatLng(lats.reduce((a, b) => a < b ? a : b),
          lngs.reduce((a, b) => a < b ? a : b)),
      northeast: LatLng(lats.reduce((a, b) => a > b ? a : b),
          lngs.reduce((a, b) => a > b ? a : b)),
    );
    ctrl.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  @override
  Widget build(BuildContext context) {
    if (AppConfig.googleMapsApiKey.isEmpty) return _placeholder();
    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(daweiCenterLat, daweiCenterLng),
        zoom: 13.5,
      ),
      markers: _markers,
      polylines: _lines,
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      onMapCreated: (c) {
        _ctrl = c;
        _fit();
      },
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
                child: Icon(Icons.map_outlined, size: 48, color: Colors.white)),
            for (final p in widget.points)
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
