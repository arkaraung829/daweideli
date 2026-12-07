import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/add_phone_screen.dart';
import 'screens/customer/customer_home_screen.dart';
import 'screens/driver/driver_home_screen.dart';

/// Auth-gated, role-based routing.
/// signedOut → /sign-in · needsPhone → /add-phone · ready → role home.
GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      switch (auth.status) {
        case AuthStatus.unknown:
          return null; // show splash/loading at '/'
        case AuthStatus.signedOut:
          return loc == '/sign-in' ? null : '/sign-in';
        case AuthStatus.needsPhone:
          return loc == '/add-phone' ? null : '/add-phone';
        case AuthStatus.ready:
          final home = auth.profile?.role == UserRole.driver
              ? '/driver'
              : '/customer';
          if (loc == '/' || loc == '/sign-in' || loc == '/add-phone') {
            return home;
          }
          return null;
      }
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const _Splash()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInScreen()),
      GoRoute(path: '/add-phone', builder: (_, __) => const AddPhoneScreen()),
      GoRoute(path: '/customer', builder: (_, __) => const CustomerHomeScreen()),
      GoRoute(path: '/driver', builder: (_, __) => const DriverHomeScreen()),
    ],
  );
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
