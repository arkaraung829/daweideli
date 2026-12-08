import 'package:dawei_common/dawei_common.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'driver/driver_controller.dart';
import 'firebase_options.dart';
import 'router.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }
  if (AppConfig.isConfigured) {
    await SupabaseService.init();
  } else {
    debugPrint('Supabase not configured - preview mode.');
  }
  runApp(const DaweiDeliDriverApp());
}

class DaweiDeliDriverApp extends StatelessWidget {
  const DaweiDeliDriverApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DriverController()),
      ],
      child: Builder(
        builder: (context) {
          final auth = context.watch<AuthProvider>();
          return MaterialApp.router(
            title: 'DaweiDeli Driver',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            routerConfig: buildRouter(auth),
          );
        },
      ),
    );
  }
}
