import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';

/// C2 — Customer home. Map stage + "Where to deliver?" bottom sheet.
/// Map widget + A/B picker + price flow wired in Phase 2 (see mockups C2–C8).
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().profile?.fullName ?? '';
    return Scaffold(
      body: Stack(
        children: [
          // TODO(phase2): GoogleMap here.
          Container(color: const Color(0xFFDCE9F7)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circle(Icons.menu,
                      () => context.read<AuthProvider>().signOut()),
                  _circle(Icons.notifications_none, () {}),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hi $name', style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () {}, // TODO(phase2): open Set A/B flow
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Row(
                  children: [
                    Text('📦  ', style: TextStyle(fontSize: 18)),
                    Text('ဘယ်ကိုပို့မလဲ?  Where to deliver?',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(icon, color: AppColors.text)),
      );
}
