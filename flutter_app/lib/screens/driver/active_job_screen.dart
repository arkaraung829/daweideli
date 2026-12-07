import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme.dart';
import '../../widgets/map_view.dart';

/// D5/D6 — Active job: go to pickup → photo proof → go to drop-off →
/// collect cash fee → photo proof → delivered. Preview advances with buttons.
class ActiveJobScreen extends StatefulWidget {
  const ActiveJobScreen({super.key});
  @override
  State<ActiveJobScreen> createState() => _ActiveJobScreenState();
}

class _ActiveJobScreenState extends State<ActiveJobScreen> {
  int _stage = 0; // 0 go to A, 1 go to B, 2 done

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const Expanded(child: MapView(points: [])),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            decoration: const BoxDecoration(color: Colors.white),
            child: _body(context),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    switch (_stage) {
      case 0:
        return _panel(
          'Go to pickup (A)',
          'Myoma Market · 600 m',
          '📷 ကုန်ယူပြီ · Picked up',
          () => setState(() => _stage = 1),
        );
      case 1:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Go to drop-off (B)',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const Text('Dawei Hospital · 1.2 km',
                style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC7DDF7)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Collect delivery fee'),
                  Text('2,000 Ks',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: AppColors.accent)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => setState(() => _stage = 2),
              child: const Text('📷 ပို့ပြီး · Delivered'),
            ),
          ],
        );
      default:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 40)),
            const Text('Job complete  ·  +2,000 Ks',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go('/driver'),
              child: const Text('နောက်တစ်ခု · Next job'),
            ),
          ],
        );
    }
  }

  Widget _panel(String title, String sub, String action, VoidCallback onTap) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(sub, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 10),
          OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.call),
              label: const Text('Call sender')),
          const SizedBox(height: 8),
          FilledButton(onPressed: onTap, child: Text(action)),
        ],
      );
}
