import 'package:dawei_common/dawei_common.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'booking/booking_controller.dart';
import 'driver/driver_controller.dart';
import 'firebase_options.dart';
import 'router.dart';
import 'theme.dart';
import 'widgets/offline_banner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase (push). Guarded: missing config (e.g. iOS without APNs) won't crash.
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }

  if (AppConfig.isConfigured) {
    await SupabaseService.init();
  } else {
    // Allows the UI to boot for design review before keys are set (see SETUP.md).
    debugPrint('⚠️  Supabase not configured — running in preview mode.');
  }

  runApp(const DaweiDeliApp());
}

class DaweiDeliApp extends StatelessWidget {
  const DaweiDeliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookingController()),
        ChangeNotifierProvider(create: (_) => DriverController()),
      ],
      child: Builder(
        builder: (context) {
          final auth = context.watch<AuthProvider>();
          final router = buildRouter(auth);
          return MaterialApp.router(
            title: 'DaweiDeli',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            routerConfig: router,
            builder: (context, child) =>
                OfflineBanner(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
    );
  }
}
