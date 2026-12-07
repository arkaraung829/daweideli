import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';

/// D3/D4 — Driver home: online toggle + incoming job card (preview: a sample
/// job appears a moment after going online). Live job stream wires in Phase 3.
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});
  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  final _svc = SupabaseService.instance;
  bool _online = false;
  bool _hasJob = false;

  Future<void> _toggle() async {
    setState(() {
      _online = !_online;
      _hasJob = false;
    });
    if (AppConfig.isConfigured) await _svc.setOnline(_online);
    if (_online) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _online) setState(() => _hasJob = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().profile?.fullName ?? 'Driver';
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
        child: _hasJob ? _jobCard(context) : _toggleUi(),
      ),
    );
  }

  Widget _toggleUi() => Column(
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
                child: Text(_online ? 'ONLINE\nအွန်လိုင်း' : 'GO ONLINE',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(_online ? 'Waiting for jobs…' : 'Tap to go online',
              style: const TextStyle(color: AppColors.muted)),
        ],
      );

  Widget _jobCard(BuildContext context) => Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(20)),
                child: const Text('NEW JOB · ⏱ 15s',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12)),
              ),
              const SizedBox(height: 10),
              const Text('🟢 Myoma Market (A)'),
              const Text('🔴 Dawei Hospital (B)'),
              const SizedBox(height: 6),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('3.2 km · ~12 min'),
                  Text('Fee 2,000 Ks',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _hasJob = false),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => context.push('/driver/job'),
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
