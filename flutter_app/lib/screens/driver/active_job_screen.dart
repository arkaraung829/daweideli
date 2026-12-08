import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../driver/driver_controller.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// D5/D6 — Active job (Uber-Driver style): full map with the route, a step
/// sheet, call button, collect-fee card, and camera photo-proof at each stage.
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

  Future<void> _call(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          MapView(points: points),
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 16)],
              ),
              child: _busy
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()))
                  : _body(context, d),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, DriverController d) {
    final o = d.active;
    final ks = NumberFormat.decimalPattern();
    switch (_stage) {
      case 0:
        return _step(
          title: 'Pick up the item',
          place: o?.pickup.label ?? '',
          color: AppColors.success,
          phone: o?.pickup.phone,
          callLabel: 'Call sender',
          action: '📷  Confirm pickup',
          onAction: () => _pickedUp(d),
        );
      case 1:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header('Deliver to drop-off', o?.dropoff.label ?? '', AppColors.danger),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC7DDF7)),
              ),
              child: Row(
                children: [
                  const Expanded(
                      child: Text('Collect delivery fee (cash)')),
                  Text('${ks.format(o?.deliveryFee ?? 0)} Ks',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                          fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _actions(
              phone: o?.dropoff.phone,
              callLabel: 'Call receiver',
              action: '📷  Confirm delivery',
              onAction: () => _delivered(d),
            ),
          ],
        );
      default:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 44)),
            const Text('Delivery complete',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.go('/driver'),
                child: const Text('Back online · နောက်တစ်ခု'),
              ),
            ),
          ],
        );
    }
  }

  Widget _step({
    required String title,
    required String place,
    required Color color,
    required String? phone,
    required String callLabel,
    required String action,
    required VoidCallback onAction,
  }) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(title, place, color),
          const SizedBox(height: 12),
          _actions(
              phone: phone, callLabel: callLabel, action: action, onAction: onAction),
        ],
      );

  Widget _header(String title, String place, Color color) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 12, height: 12,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                Text(place,
                    style: const TextStyle(color: AppColors.muted)),
              ],
            ),
          ),
        ],
      );

  Widget _actions({
    required String? phone,
    required String callLabel,
    required String action,
    required VoidCallback onAction,
  }) =>
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _call(phone),
              icon: const Icon(Icons.call),
              label: Text(callLabel, overflow: TextOverflow.ellipsis),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: onAction,
              style:
                  FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: Text(action),
            ),
          ),
        ],
      );
}
