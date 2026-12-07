import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';

/// D3 — Driver home. Online toggle + (when online) available job offers.
/// KYC gating, live location streaming, and the job flow land in Phase 3.
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});
  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  final _svc = SupabaseService.instance;
  bool _online = false;

  Future<void> _toggle() async {
    setState(() => _online = !_online);
    await _svc.setOnline(_online); // TODO(phase3): guard on KYC approved
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().profile?.fullName ?? 'Driver';
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _toggle,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _online ? AppColors.success : const Color(0xFFB7C2C2),
                ),
                child: Center(
                  child: Text(
                    _online ? 'ONLINE\nအွန်လိုင်း' : 'OFFLINE\nတက်ရန်',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (_online)
              const Text('Waiting for jobs…',
                  style: TextStyle(color: AppColors.muted))
            else
              const Text('Tap to go online',
                  style: TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
