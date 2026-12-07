import 'package:flutter/material.dart';

import '../../theme.dart';

/// D8 — Earnings & commission owed (settle via KBZPay + proof in Phase 3).
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Today', style: TextStyle(color: AppColors.muted)),
                  Text('24,000 Ks',
                      style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                  Text('12 jobs', style: TextStyle(color: AppColors.muted)),
                ],
              ),
            ),
          ),
          const Card(
            child: ListTile(
              title: Text('This week'),
              trailing: Text('138,000 Ks',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          Card(
            color: const Color(0xFFEAF2FD),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Commission owed',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      Text('0 Ks',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.accent)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text('0% of fees at launch',
                      style: TextStyle(fontSize: 11, color: AppColors.muted)),
                  const SizedBox(height: 8),
                  FilledButton(
                      onPressed: () {},
                      child: const Text('ငွေ ပေးသွင်းမည် · Settle')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
