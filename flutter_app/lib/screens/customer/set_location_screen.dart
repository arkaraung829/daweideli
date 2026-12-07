import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../booking/booking_controller.dart';
import '../../widgets/map_view.dart';

/// C3 — Set pickup (A) & drop-off (B).
/// Preview: quick-pick Dawei presets. Phase 2-real: map pin-drop + autocomplete.
class SetLocationScreen extends StatefulWidget {
  const SetLocationScreen({super.key});
  @override
  State<SetLocationScreen> createState() => _SetLocationScreenState();
}

class _SetLocationScreenState extends State<SetLocationScreen> {
  DaweiPlace? _a;
  DaweiPlace? _b;

  @override
  Widget build(BuildContext context) {
    final booking = context.read<BookingController>();
    final points = <MapPoint>[
      if (_a != null) MapPoint(_a!.lat, _a!.lng, pinGreen, 'A'),
      if (_b != null) MapPoint(_b!.lat, _b!.lng, pinRed, 'B'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Set pickup & drop-off')),
      body: Column(
        children: [
          SizedBox(height: 200, child: MapView(points: points)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _picker('🟢 Pickup (A)', _a, (p) => setState(() => _a = p)),
                const SizedBox(height: 12),
                _picker('🔴 Drop-off (B)', _b, (p) => setState(() => _b = p)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: (_a != null && _b != null && _a != _b)
                  ? () {
                      booking.setPickup(_a!.toPoint());
                      booking.setDropoff(_b!.toPoint());
                      context.push('/customer/price');
                    }
                  : null,
              child: const Text('နေရာ အတည်ပြုမည် · Confirm points'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _picker(String label, DaweiPlace? sel, ValueChanged<DaweiPlace> onPick) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in daweiPlaces)
              ChoiceChip(
                label: Text(p.name),
                selected: sel == p,
                onSelected: (_) => onPick(p),
                selectedColor: const Color(0xFFEAF2FD),
              ),
          ],
        ),
      ],
    );
  }
}
