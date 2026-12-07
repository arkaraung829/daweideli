import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';

/// C9/S7 — Order history (with empty state).
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<DeliveryOrder>? _orders;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (AppConfig.isConfigured) {
      final list = await SupabaseService.instance.myOrders();
      if (mounted) setState(() => _orders = list);
    } else {
      setState(() => _orders = const []); // preview: empty
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = _orders;
    return Scaffold(
      appBar: AppBar(title: const Text('Order history')),
      body: orders == null
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? _empty()
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final o = orders[i];
                    return Card(
                      child: ListTile(
                        title: Text(
                            '${o.pickup.label ?? 'A'} → ${o.dropoff.label ?? 'B'}'),
                        subtitle: Text(
                            '${DateFormat.yMMMd().format(o.createdAt)} · ${o.deliveryFee} Ks'),
                        trailing: Text(o.status.name),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _empty() => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('📦', style: TextStyle(fontSize: 52)),
            SizedBox(height: 8),
            Text('No deliveries yet',
                style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 4),
            Text('Your past deliveries will show up here.',
                style: TextStyle(color: AppColors.muted)),
          ],
        ),
      );
}
