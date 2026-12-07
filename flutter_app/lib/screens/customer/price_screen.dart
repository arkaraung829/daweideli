import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../booking/booking_controller.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// C4 — Price & vehicle. Flat delivery fee, cash primary. No item/COD.
class PriceScreen extends StatelessWidget {
  const PriceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingController>();
    final ks = NumberFormat.decimalPattern();
    final points = [
      MapPoint(booking.pickup!.lat, booking.pickup!.lng, pinGreen, 'A'),
      MapPoint(booking.dropoff!.lat, booking.dropoff!.lng, pinRed, 'B'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('A → B')),
      body: Column(
        children: [
          SizedBox(height: 180, child: MapView(points: points)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF2FD),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Text('🏍', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Motorbike',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                            Text('up to 10kg',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      Text('${ks.format(booking.fee)} Ks',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _row('💵 Pay fee with', 'Cash'),
                _row('Distance', '${booking.distanceKm.toStringAsFixed(1)} km'),
                _row('Delivery fee', '${ks.format(booking.fee)} Ks'),
                const Divider(),
                _row('Total', '${ks.format(booking.fee)} Ks', bold: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: booking.finding
                  ? null
                  : () async {
                      try {
                        await booking.findDriver();
                        if (context.mounted) context.push('/customer/trip');
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Could not request: $e')));
                        }
                      }
                    },
              child: booking.finding
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('ကား ရှာမည် · Find a driver'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String l, String r, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l),
            Text(r,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                    fontSize: bold ? 16 : 14)),
          ],
        ),
      );
}
