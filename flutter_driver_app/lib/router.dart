import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/add_phone_screen.dart';
import 'screens/driver/driver_home_screen.dart';
import 'screens/driver/active_job_screen.dart';
import 'screens/driver/earnings_screen.dart';
import 'screens/driver/kyc_screen.dart';

/// Driver-only routing. signedOut -> sign-in; needsPhone -> add-phone;
/// ready & driver -> home; ready & not-a-driver yet -> register (kyc).
GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      switch (auth.status) {
        case AuthStatus.unknown:
          return null;
        case AuthStatus.signedOut:
          return loc == '/sign-in' ? null : '/sign-in';
        case AuthStatus.needsPhone:
          return loc == '/add-phone' ? null : '/add-phone';
        case AuthStatus.ready:
          final isDriver = auth.profile?.role == UserRole.driver;
          if (!isDriver) return loc == '/register' ? null : '/register';
          if (loc == '/' || loc == '/sign-in' || loc == '/add-phone' ||
              loc == '/register') {
            return '/driver';
          }
          return null;
      }
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const _Splash()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInScreen()),
      GoRoute(path: '/add-phone', builder: (_, __) => const AddPhoneScreen()),
      GoRoute(path: '/register', builder: (_, __) => const KycScreen()),
      GoRoute(path: '/driver', builder: (_, __) => const DriverHomeScreen()),
      GoRoute(path: '/driver/job', builder: (_, __) => const ActiveJobScreen()),
      GoRoute(path: '/driver/earnings', builder: (_, __) => const EarningsScreen()),
    ],
  );
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
