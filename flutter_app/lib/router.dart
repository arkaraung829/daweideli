import 'package:dawei_common/dawei_common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/add_phone_screen.dart';
import 'screens/customer/customer_home_screen.dart';
import 'screens/customer/search_location_screen.dart';
import 'screens/customer/price_screen.dart';
import 'screens/customer/confirm_pickup_screen.dart';
import 'screens/customer/trip_screen.dart';
import 'screens/customer/delivered_screen.dart';
import 'screens/customer/history_screen.dart';
import 'screens/customer/profile_screen.dart';
import 'screens/customer/saved_places_screen.dart';
import 'screens/driver/driver_home_screen.dart';
import 'screens/driver/active_job_screen.dart';
import 'screens/driver/earnings_screen.dart';
import 'screens/driver/kyc_screen.dart';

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
          return null;
        case AuthStatus.signedOut:
          return loc == '/sign-in' ? null : '/sign-in';
        case AuthStatus.needsPhone:
          return loc == '/add-phone' ? null : '/add-phone';
        case AuthStatus.ready:
          final home =
              auth.profile?.role == UserRole.driver ? '/driver' : '/customer';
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

      // Customer
      GoRoute(path: '/customer', builder: (_, __) => const CustomerHomeScreen()),
      GoRoute(
          path: '/customer/new', builder: (_, __) => const SearchLocationScreen()),
      GoRoute(path: '/customer/price', builder: (_, __) => const PriceScreen()),
      GoRoute(
          path: '/customer/confirm-pickup',
          builder: (_, __) => const ConfirmPickupScreen()),
      GoRoute(path: '/customer/trip', builder: (_, __) => const TripScreen()),
      GoRoute(
          path: '/customer/delivered',
          builder: (_, __) => const DeliveredScreen()),
      GoRoute(
          path: '/customer/history', builder: (_, __) => const HistoryScreen()),
      GoRoute(
          path: '/customer/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(
          path: '/customer/saved-places',
          builder: (_, __) => const SavedPlacesScreen()),

      // Driver
      GoRoute(path: '/driver', builder: (_, __) => const DriverHomeScreen()),
      GoRoute(path: '/driver/kyc', builder: (_, __) => const KycScreen()),
      GoRoute(path: '/driver/job', builder: (_, __) => const ActiveJobScreen()),
      GoRoute(
          path: '/driver/earnings', builder: (_, __) => const EarningsScreen()),
    ],
  );
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
