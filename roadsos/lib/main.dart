// ============================================================
// RoadSoS — App Entry Point
// Member 1: Lead Dev | Flutter App Architecture
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/app_router.dart';
import 'core/services/local_storage_service.dart';
import 'core/constants/app_constants.dart';

// TODO: Replace with generated firebase_options.dart
// import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait orientation for emergency usability
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.backgroundDark,
    ),
  );

  // Init local storage first (needed before FirebaseApp so contacts load fast)
  await LocalStorageService.instance.init();

  // Firebase
  try {
    await Firebase.initializeApp(
      // options: DefaultFirebaseOptions.currentPlatform,
    );
    // Anonymous auth — no personal data stored
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (e) {
    // Firebase init optional — app works fully offline
    debugPrint('[RoadSoS] Firebase unavailable — offline mode: $e');
  }

  runApp(
    const ProviderScope(
      child: RoadSoSApp(),
    ),
  );
}

class RoadSoSApp extends ConsumerWidget {
  const RoadSoSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = LocalStorageService.instance;
    final initialRoute = storage.onboardingDone
        ? AppRoutes.home
        : AppRoutes.onboarding;

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: initialRoute,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
