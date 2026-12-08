import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';

/// D8 — Earnings & commission owed (live from Supabase).
class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});
  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  Map<String, int>? _data;
  final _ks = NumberFormat.decimalPattern();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!AppConfig.isConfigured) {
      setState(() => _data = {
            'todayFees': 0,
            'todayJobs': 0,
            'weekFees': 0,
            'weekJobs': 0,
            'commissionOwed': 0,
          });
      return;
    }
    try {
      final d = await SupabaseService.instance.driverEarnings();
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not load earnings: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: d == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Text('Today',
                              style: TextStyle(color: AppColors.muted)),
                          Text('${_ks.format(d['todayFees'])} Ks',
                              style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary)),
                          Text('${d['todayJobs']} jobs',
                              style: const TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      title: const Text('This week'),
                      subtitle: Text('${d['weekJobs']} jobs'),
                      trailing: Text('${_ks.format(d['weekFees'])} Ks',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  Card(
                    color: const Color(0xFFEAF2FD),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Commission owed',
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                              Text('${_ks.format(d['commissionOwed'])} Ks',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.accent)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text('Settle with the platform periodically',
                              style:
                                  TextStyle(fontSize: 11, color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
