import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../services/geocode_service.dart';
import '../../services/location_service.dart';
import '../../services/places_store.dart';
import '../../theme.dart';

/// Move-the-map pin picker. The pin stays centered; the user drags the map to
/// position it (Uber-style), then confirms. Returns a [SavedPlace].
class MapPickerScreen extends StatefulWidget {
  final String title;
  const MapPickerScreen({super.key, this.title = 'Set location'});
  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  GoogleMapController? _ctrl;
  LatLng _center = const LatLng(daweiCenterLat, daweiCenterLng);
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _goToCurrent();
  }

  Future<void> _goToCurrent() async {
    final pos = await LocationService.instance.current();
    if (pos != null && mounted) {
      final c = LatLng(pos.latitude, pos.longitude);
      setState(() => _center = c);
      _ctrl?.animateCamera(CameraUpdate.newLatLng(c));
    }
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final label = await GeocodeService.instance.label(_center.latitude, _center.longitude);
    if (!mounted) return;
    Navigator.pop(context, SavedPlace(label, _center.latitude, _center.longitude));
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = AppConfig.googleMapsApiKey.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        alignment: Alignment.center,
        children: [
          if (hasKey)
            GoogleMap(
              initialCameraPosition:
                  CameraPosition(target: _center, zoom: 15),
              onMapCreated: (c) => _ctrl = c,
              onCameraMove: (pos) => _center = pos.target,
              myLocationButtonEnabled: true,
              myLocationEnabled: true,
              zoomControlsEnabled: false,
            )
          else
            Container(color: const Color(0xFFDCE9F7)),
          // Fixed center pin (sits slightly above center so the tip marks the spot)
          const Padding(
            padding: EdgeInsets.only(bottom: 36),
            child: Icon(Icons.location_pin, size: 48, color: AppColors.danger),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: FilledButton(
              onPressed: _busy ? null : _confirm,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Confirm location'),
            ),
          ),
        ],
      ),
    );
  }
}
