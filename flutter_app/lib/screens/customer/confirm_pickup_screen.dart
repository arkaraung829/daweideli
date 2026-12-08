import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../booking/booking_controller.dart';
import '../../services/geocode_service.dart';
import '../../theme.dart';

/// Uber-style confirm-pickup: the map centres on the pickup with a fixed pin;
/// drag to adjust, then "Confirm pickup" requests a driver.
class ConfirmPickupScreen extends StatefulWidget {
  const ConfirmPickupScreen({super.key});
  @override
  State<ConfirmPickupScreen> createState() => _ConfirmPickupScreenState();
}

class _ConfirmPickupScreenState extends State<ConfirmPickupScreen> {
  late LatLng _center;
  String _label = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<BookingController>().pickup;
    _center = LatLng(p?.lat ?? daweiCenterLat, p?.lng ?? daweiCenterLng);
    _label = p?.label ?? 'Pickup';
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final booking = context.read<BookingController>();
    final label =
        await GeocodeService.instance.label(_center.latitude, _center.longitude);
    booking.setPickup(
        GeoPoint(_center.latitude, _center.longitude, label: label));
    try {
      await booking.findDriver();
      if (mounted) context.pushReplacement('/customer/trip');
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not request: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = AppConfig.googleMapsApiKey.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm pickup')),
      body: Stack(
        alignment: Alignment.center,
        children: [
          if (hasKey)
            GoogleMap(
              initialCameraPosition: CameraPosition(target: _center, zoom: 16),
              onCameraMove: (pos) => _center = pos.target,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: false,
            )
          else
            Container(color: const Color(0xFFDCE9F7)),
          const Padding(
            padding: EdgeInsets.only(bottom: 36),
            child: Icon(Icons.location_pin, size: 48, color: AppColors.success),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8)
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.trip_origin,
                          color: AppColors.success, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(_label,
                              maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy ? null : _confirm,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Confirm pickup · ကားခေါ်မည်'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
