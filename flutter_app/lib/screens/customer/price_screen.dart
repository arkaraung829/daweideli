import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../booking/booking_controller.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// C4 — "Choose your ride" (Uber-style): route on the map, a selectable vehicle
/// list with price + ETA, payment method, then confirm → confirm-pickup.
class PriceScreen extends StatelessWidget {
  const PriceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingController>();
    final ks = NumberFormat.decimalPattern();
    final etaMin = (booking.distanceKm / 0.25).round().clamp(5, 60); // ~15km/h
    final points = [
      MapPoint(booking.pickup!.lat, booking.pickup!.lng, pinGreen, 'A'),
      MapPoint(booking.dropoff!.lat, booking.dropoff!.lng, pinRed, 'B'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Choose your ride')),
      body: Column(
        children: [
          SizedBox(height: 200, child: MapView(points: points)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                // Route summary
                Row(
                  children: [
                    const Icon(Icons.route, size: 16, color: AppColors.muted),
                    const SizedBox(width: 8),
                    Text('${booking.distanceKm.toStringAsFixed(1)} km · ~$etaMin min',
                        style: const TextStyle(color: AppColors.muted)),
                  ],
                ),
                const SizedBox(height: 12),
                // Vehicle option (selected)
                _vehicle(
                  emoji: '🏍',
                  name: 'Motorbike',
                  sub: 'Up to 10kg · ~$etaMin min',
                  price: '${ks.format(booking.fee)} Ks',
                  selected: true,
                ),
                const SizedBox(height: 10),
                // Payment row
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.payments_outlined, color: AppColors.primary),
                      SizedBox(width: 12),
                      Expanded(child: Text('Cash')),
                      Text('Change', style: TextStyle(color: AppColors.primary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: FilledButton(
                onPressed: () => context.push('/customer/confirm-pickup'),
                child: Text('Confirm Motorbike · ${ks.format(booking.fee)} Ks'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _vehicle({
    required String emoji,
    required String name,
    required String sub,
    required String price,
    required bool selected,
  }) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF2FD) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFE2E8F0),
              width: selected ? 2 : 1),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(sub,
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            Text(price,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 15)),
          ],
        ),
      );
}
