import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';

/// C1 — Google sign-in (see design/mockups.html).
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            const Text('🏍 DaweiDeli Driver',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary)),
            const SizedBox(height: 6),
            const Text('ယာဉ်မောင်း အကောင့်',
                style: TextStyle(color: AppColors.muted)),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => auth.signInWithGoogle(),
              icon: const Text('G',
                  style: TextStyle(
                      color: Color(0xFF4285F4), fontWeight: FontWeight.w900)),
              label: const Text('Continue with Google'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF3C4043),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            const SizedBox(height: 14),
            const Text('By continuing you agree to our Terms',
                style: TextStyle(fontSize: 11, color: AppColors.muted)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
