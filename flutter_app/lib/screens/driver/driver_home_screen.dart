import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../driver/driver_controller.dart';
import '../../theme.dart';

/// D3/D4 — Driver home: online toggle (streams live GPS) + incoming job cards
/// from the live `searching` feed. Accepting routes to the active-job flow.
class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().profile?.fullName ?? 'Driver';
    final d = context.watch<DriverController>();
    final ks = NumberFormat.decimalPattern();
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
              onPressed: () => context.push('/driver/earnings'),
              icon: const Icon(Icons.account_balance_wallet_outlined)),
          IconButton(
              onPressed: () {
                context.read<AuthProvider>().signOut();
                context.go('/');
              },
              icon: const Icon(Icons.logout)),
        ],
      ),
      body: Center(
        child: d.jobs.isNotEmpty ? _jobCard(context, d, ks) : _toggle(context, d),
      ),
    );
  }

  Widget _toggle(BuildContext context, DriverController d) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => d.goOnline(!d.online),
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: d.online ? AppColors.success : const Color(0xFFB7C2C2),
              ),
              child: Center(
                child: Text(d.online ? 'ONLINE\nအွန်လိုင်း' : 'GO ONLINE',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(d.online ? 'Waiting for jobs… (sharing your location)' : 'Tap to go online',
              style: const TextStyle(color: AppColors.muted)),
        ],
      );

  Widget _jobCard(BuildContext context, DriverController d, NumberFormat ks) {
    final o = d.jobs.first;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(20)),
              child: const Text('NEW JOB',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12)),
            ),
            const SizedBox(height: 10),
            Text('🟢 ${o.pickup.label ?? 'Pickup'}'),
            Text('🔴 ${o.dropoff.label ?? 'Drop-off'}'),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${o.distanceKm.toStringAsFixed(1)} km'),
                Text('Fee ${ks.format(o.deliveryFee)} Ks',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => d.goOnline(true), // refresh / keep waiting
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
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
                    child: const Text('လက်ခံမည် · Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
