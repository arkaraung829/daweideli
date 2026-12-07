import 'package:flutter/material.dart';

import '../../theme.dart';

/// D1 — Driver KYC: NRC + selfie + driving license + plate.
/// Camera capture + upload wired in Phase 3 (uses SupabaseService.uploadProof).
class KycScreen extends StatelessWidget {
  const KycScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Driver registration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Step 1 of 1',
              style: TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 8),
          _upload('📷  Photograph your NRC / ID'),
          _upload('🤳  Take a selfie'),
          _upload('🪪  Driving license'),
          const TextField(
            decoration: InputDecoration(
                labelText: 'Plate number — 1A/____',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {},
            child: const Text('ဆက်လက်မည် · Submit for review'),
          ),
        ],
      ),
    );
  }

  Widget _upload(String label) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
            child: Text(label, style: const TextStyle(color: AppColors.muted))),
      );
}
