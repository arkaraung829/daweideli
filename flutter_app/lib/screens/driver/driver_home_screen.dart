import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../driver/driver_controller.dart';
import '../../theme.dart';
import '../../widgets/map_view.dart';

/// D3/D4 — Driver home (Uber-Driver style): full-screen map, GO toggle, earnings
/// pill, and an animated incoming-job card from the live feed.
class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().profile?.fullName ?? 'Driver';
    final d = context.watch<DriverController>();
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const MapView(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _pill(
                    child: Row(children: [
                      Container(
                        width: 8, height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: d.online ? AppColors.success : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(name.split(' ').first,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                  Row(children: [
                    _iconPill(Icons.account_balance_wallet_outlined,
                        () => context.push('/driver/earnings')),
                    const SizedBox(width: 8),
                    _iconPill(Icons.logout, () {
                      context.read<AuthProvider>().signOut();
                      context.go('/');
                    }),
                  ]),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: d.jobs.isNotEmpty
                ? _jobCard(context, d)
                : _toggle(context, d),
          ),
        ],
      ),
    );
  }

  Widget _toggle(BuildContext context, DriverController d) => Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 16)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(d.online ? 'You\'re online 🟢' : 'You\'re offline',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 2),
            Text(
                d.online
                    ? 'Waiting for nearby jobs… sharing your location'
                    : 'Go online to start receiving delivery jobs',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => d.goOnline(!d.online),
                style: FilledButton.styleFrom(
                    backgroundColor:
                        d.online ? AppColors.danger : AppColors.success),
                child: Text(d.online ? 'GO OFFLINE' : 'GO ONLINE',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      );

  Widget _jobCard(BuildContext context, DriverController d) {
    final o = d.jobs.first;
    final ks = NumberFormat.decimalPattern();
    final eta = (o.distanceKm / 0.25).round().clamp(5, 60);
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 18)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 15s countdown bar
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: const Duration(seconds: 15),
            builder: (_, v, __) => ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 6,
                backgroundColor: const Color(0xFFE2E8F0),
                color: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('NEW DELIVERY',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: AppColors.accent)),
              const Spacer(),
              Text('${ks.format(o.deliveryFee)} Ks',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 10),
          _leg(AppColors.success, o.pickup.label ?? 'Pickup'),
          _leg(AppColors.danger, o.dropoff.label ?? 'Drop-off', last: true),
          const SizedBox(height: 4),
          Text('${o.distanceKm.toStringAsFixed(1)} km · ~$eta min',
              style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => d.goOnline(true),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48)),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () async {
                    try {
                      await d.accept(o);
                      if (context.mounted) context.push('/driver/job');
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not accept: $e')));
                      }
                    }
                  },
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48)),
                  child: const Text('ACCEPT',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _leg(Color color, String label, {bool last = false}) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              if (!last)
                Container(width: 2, height: 20, color: const Color(0xFFE2E8F0)),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      );

  Widget _pill({required Widget child}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: child,
      );

  Widget _iconPill(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white,
            child: Icon(icon, color: AppColors.text, size: 20)),
      );
}
