import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'services/purchases_service.dart';
import 'app.dart';

Future<void> main() async {
  // ensureInitialized MUST be called inside runZonedGuarded so that both it
  // and runApp share the same zone — Flutter's binding enforces this.
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Pre-warm SharedPreferences so the platform channel is established
      // before any widget tries to use it. Wrapped in try/catch so a
      // channel error on first install never blocks the rest of startup.
      try {
        await SharedPreferences.getInstance();
      } catch (_) {
        // Will be retried lazily when a feature actually needs it.
      }

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // -----------------------------------------------------------------------
      // Firebase Crashlytics
      // -----------------------------------------------------------------------
      final crashlytics = FirebaseCrashlytics.instance;

      FlutterError.onError = crashlytics.recordFlutterFatalError;

      PlatformDispatcher.instance.onError = (error, stack) {
        crashlytics.recordError(error, stack, fatal: true);
        return true;
      };

      // In debug mode keep Crashlytics disabled so local logs stay readable.
      await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

      // -----------------------------------------------------------------------
      // RevenueCat
      // -----------------------------------------------------------------------
      await PurchasesService.instance.init(
        userId: FirebaseAuth.instance.currentUser?.uid,
      );

      // -----------------------------------------------------------------------
      // UI settings
      // -----------------------------------------------------------------------
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      );

      runApp(const SBoardApp());
    },
    (error, stack) =>
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
  );
}
