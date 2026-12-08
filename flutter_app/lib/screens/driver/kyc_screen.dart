import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';

/// D1 — Become a driver. For the pilot, drivers are auto-approved on submit
/// (founder knows them); admin can suspend later. Photo upload is optional here.
class KycScreen extends StatefulWidget {
  const KycScreen({super.key});
  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  final _plate = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    final plate = _plate.text.trim();
    if (plate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter your plate number')));
      return;
    }
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().becomeDriver(plate);
      if (mounted) context.go('/driver');
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not register: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Become a driver')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Register to deliver with DaweiDeli',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const Text('You can start right away — approval is instant for the pilot.',
              style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 12),
          _upload('📷  NRC / ID (optional for pilot)'),
          _upload('🤳  Selfie (optional for pilot)'),
          TextField(
            controller: _plate,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
                labelText: 'Plate number *',
                hintText: '1A/____',
                border: const OutlineInputBorder(),
                suffixIcon: _plate.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        splashRadius: 18,
                        onPressed: () => setState(_plate.clear),
                      )
                    : null),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? '...' : 'ဆက်လက်မည် · Start delivering'),
          ),
        ],
      ),
    );
  }

  Widget _upload(String label) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
            child: Text(label, style: const TextStyle(color: AppColors.muted))),
      );
}
