import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../booking/booking_controller.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// C5–C7 — Finding → driver found → live tracking, plus the no-driver state.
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

    final searching = !booking.noDriver &&
        (order == null || order.status == OrderStatus.searching);
    final points = <MapPoint>[
      if (booking.pickup != null)
        MapPoint(booking.pickup!.lat, booking.pickup!.lng, pinGreen, 'A'),
      if (booking.dropoff != null)
        MapPoint(booking.dropoff!.lat, booking.dropoff!.lng, pinRed, 'B'),
    ];

    Widget sheet;
    if (booking.noDriver) {
      sheet = _noDriver(context);
    } else if (searching) {
      sheet = _searching(context);
    } else {
      sheet = _tracking(context, order!);
    }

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
            child: sheet,
          ),
        ],
      ),
    );
  }

  Widget _liveMap(DeliveryOrder? order, List<MapPoint> points) {
    final driverId = order?.driverId;
    if (!AppConfig.isConfigured || driverId == null) {
      return MapView(points: points);
    }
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
            onPressed: () => _confirmCancel(context),
            child: const Text('Cancel'),
          ),
        ],
      );

  Widget _noDriver(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('😕', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 4),
          const Text('No driver available',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6, horizontal: 20),
            child: Text('All riders are busy right now. Try again in a moment.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 13)),
          ),
          FilledButton(
            onPressed: () => context.read<BookingController>().retry(),
            child: const Text('ထပ်ရှာမည် · Try again'),
          ),
          TextButton(
            onPressed: () => _confirmCancel(context),
            child: const Text('Cancel request'),
          ),
        ],
      );

  Future<void> _confirmCancel(BuildContext context) async {
    final reasons = [
      '⏱ Driver taking too long',
      '📍 Wrong pickup/drop-off',
      '🔁 Booked by mistake',
      '💬 Other',
    ];
    final booking = context.read<BookingController>();
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Why are you cancelling?',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            for (final r in reasons)
              ListTile(title: Text(r), onTap: () => Navigator.pop(context, r)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    await booking.cancel(chosen);
    if (context.mounted) context.go('/customer');
  }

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
                onPressed: () async {
                  final id = o.driverId;
                  if (id == null) return;
                  final ph = await SupabaseService.instance.driverPhone(id);
                  if (ph != null) {
                    final uri = Uri(scheme: 'sms', path: ph);
                    if (await canLaunchUrl(uri)) await launchUrl(uri);
                  }
                },
                icon: const Icon(Icons.message_outlined)),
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
