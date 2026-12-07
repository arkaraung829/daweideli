import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../booking/booking_controller.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// C5–C7 — Finding driver → driver found → live tracking, in one reactive screen.
/// Jumps to the rate screen when delivered.
class TripScreen extends StatelessWidget {
  const TripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingController>();
    final order = booking.order;

    if (order != null && order.status == OrderStatus.delivered) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.pushReplacement('/customer/delivered');
      });
    }

    final searching = order == null || order.status == OrderStatus.searching;
    final points = <MapPoint>[
      if (booking.pickup != null)
        MapPoint(booking.pickup!.lat, booking.pickup!.lng, pinGreen, 'A'),
      if (booking.dropoff != null)
        MapPoint(booking.dropoff!.lat, booking.dropoff!.lng, pinRed, 'B'),
    ];

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: _liveMap(order, points)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: searching ? _searching(context) : _tracking(context, order),
          ),
        ],
      ),
    );
  }

  Widget _liveMap(DeliveryOrder? order, List<MapPoint> points) {
    final driverId = order?.driverId;
    if (!AppConfig.isConfigured || driverId == null) return MapView(points: points);
    return StreamBuilder<Driver>(
      stream: SupabaseService.instance.watchDriver(driverId),
      builder: (context, snap) {
        final pts = [...points];
        final d = snap.data;
        if (d != null && d.currentLat != null && d.currentLng != null) {
          pts.add(MapPoint(d.currentLat!, d.currentLng!, AppColors.primary, 'D'));
        }
        return MapView(points: pts);
      },
    );
  }

  Widget _searching(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 14),
          const Text('ကား ရှာနေသည်… · Finding a driver',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              context.read<BookingController>().reset();
              context.go('/customer');
            },
            child: const Text('Cancel'),
          ),
        ],
      );

  Widget _tracking(BuildContext context, DeliveryOrder o) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _step('Picked up', o.status.index >= OrderStatus.pickedUp.index),
        _step('In transit', o.status.index >= OrderStatus.inTransit.index),
        _step('Delivered', o.status == OrderStatus.delivered),
        const Divider(),
        Row(
          children: [
            const CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Text('🧑', style: TextStyle(fontSize: 18))),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Ko Aung  ⭐ 4.8\n1A/2345 · Honda',
                  style: TextStyle(fontSize: 13)),
            ),
            IconButton(
                onPressed: () async {
                  final id = o.driverId;
                  if (id == null) return;
                  final ph = await SupabaseService.instance.driverPhone(id);
                  if (ph != null) {
                    final uri = Uri(scheme: 'tel', path: ph);
                    if (await canLaunchUrl(uri)) await launchUrl(uri);
                  }
                },
                icon: const Icon(Icons.call, color: AppColors.primary)),
            IconButton(
                onPressed: () {}, icon: const Icon(Icons.message_outlined)),
          ],
        ),
      ],
    );
  }

  Widget _step(String label, bool done) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(done ? Icons.check_circle : Icons.circle_outlined,
                size: 18, color: done ? AppColors.success : Colors.grey),
            const SizedBox(width: 10),
            Text(label,
                style: TextStyle(
                    fontWeight: done ? FontWeight.w700 : FontWeight.w400)),
          ],
        ),
      );
}
