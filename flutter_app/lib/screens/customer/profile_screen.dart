import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';

/// C11 — Profile / menu.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AuthProvider>().profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primary,
                      child: Text('🧑', style: TextStyle(fontSize: 22))),
                  const SizedBox(height: 8),
                  Text(p?.fullName ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(p?.phone ?? p?.email ?? '',
                      style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: const Text('Saved places'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/customer/saved-places')),
                const ListTile(
                    leading: Icon(Icons.language), title: Text('Language · မြန်မာ')),
                const ListTile(
                    leading: Icon(Icons.help_outline),
                    title: Text('Help & support')),
                ListTile(
                  leading: const Icon(Icons.motorcycle, color: AppColors.primary),
                  title: const Text('Become a driver'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/driver/kyc'),
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.danger),
                  title: const Text('Log out',
                      style: TextStyle(color: AppColors.danger)),
                  onTap: () {
                    context.read<AuthProvider>().signOut();
                    context.go('/');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
