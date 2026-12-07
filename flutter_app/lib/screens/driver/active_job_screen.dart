import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

import '../../driver/driver_controller.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// D5/D6 — Active job: go to pickup → camera photo-proof → go to drop-off →
/// collect cash fee → camera photo-proof → delivered. Real photo + GPS via
/// DriverController (uploads to Supabase storage, advances status).
class ActiveJobScreen extends StatefulWidget {
  const ActiveJobScreen({super.key});
  @override
  State<ActiveJobScreen> createState() => _ActiveJobScreenState();
}

class _ActiveJobScreenState extends State<ActiveJobScreen> {
  int _stage = 0; // 0 go to A, 1 go to B, 2 done
  bool _busy = false;

  Future<void> _pickedUp(DriverController d) async {
    setState(() => _busy = true);
    await d.markPickedUp();
    if (mounted) setState(() { _busy = false; _stage = 1; });
  }

  Future<void> _delivered(DriverController d) async {
    setState(() => _busy = true);
    await d.markDelivered();
    if (mounted) setState(() { _busy = false; _stage = 2; });
  }

  @override
  Widget build(BuildContext context) {
    final d = context.read<DriverController>();
    final o = d.active;
    final points = <MapPoint>[
      if (o != null) MapPoint(o.pickup.lat, o.pickup.lng, pinGreen, 'A'),
      if (o != null) MapPoint(o.dropoff.lat, o.dropoff.lng, pinRed, 'B'),
    ];
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: MapView(points: points)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            color: Colors.white,
            child: _busy
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()))
                : _body(context, d),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, DriverController d) {
    final o = d.active;
    switch (_stage) {
      case 0:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Go to pickup (A)', style: _t()),
            Text(o?.pickup.label ?? '', style: _sub()),
            const SizedBox(height: 10),
            OutlinedButton.icon(
                onPressed: () => _call(o?.pickup.phone),
                icon: const Icon(Icons.call),
                label: const Text('Call sender')),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _pickedUp(d),
              icon: const Icon(Icons.camera_alt),
              label: const Text('ကုန်ယူပြီ · Picked up (photo)'),
            ),
          ],
        );
      case 1:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Go to drop-off (B)', style: _t()),
            Text(o?.dropoff.label ?? '', style: _sub()),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC7DDF7)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Collect delivery fee'),
                  Text('${o?.deliveryFee ?? 0} Ks',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, color: AppColors.accent)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
                onPressed: () => _call(o?.dropoff.phone),
                icon: const Icon(Icons.call),
                label: const Text('Call receiver')),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _delivered(d),
              icon: const Icon(Icons.camera_alt),
              label: const Text('ပို့ပြီး · Delivered (photo)'),
            ),
          ],
        );
      default:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 40)),
            const Text('Job complete', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            FilledButton(
                onPressed: () => context.go('/driver'),
                child: const Text('နောက်တစ်ခု · Next job')),
          ],
        );
    }
  }

  Future<void> _call(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  TextStyle _t() => const TextStyle(fontWeight: FontWeight.w700);
  TextStyle _sub() => const TextStyle(color: AppColors.muted);
}
