import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';
import '../../widgets/map_view.dart';

/// C2 — Customer home. Full-screen map + "Where to deliver?" bottom sheet.
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().profile?.fullName ?? '';
    return Scaffold(
      body: Stack(
        fit: StackFit.expand, // make the map fill the whole screen
        children: [
          const MapView(),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _circle(Icons.menu, () => context.push('/customer/profile')),
                    _circle(Icons.receipt_long_outlined,
                        () => context.push('/customer/history')),
                  ],
                ),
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
              onTap: () => context.push('/customer/new'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Row(
                  children: [
                    Text('📦  ', style: TextStyle(fontSize: 18)),
                    Flexible(
                      child: Text('ဘယ်ကိုပို့မလဲ?  ·  Where to?',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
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
