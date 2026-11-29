// lib/core/telemetry/telemetry_bootstrap.dart
// Optional Firebase bootstrap. The app still runs when Firebase is not configured.

import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'telemetry.dart';

class TelemetryBootstrap {
  const TelemetryBootstrap._();

  static Telemetry instance = const NoopTelemetry();
  static bool enabled = false;
  static String status = 'Telemetry belum diinisialisasi.';

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(options: _optionsFromEnvironment());
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

      instance = FirebaseTelemetry();
      enabled = true;
      status = 'Firebase aktif: Analytics dan Crashlytics mengumpulkan data.';

      FlutterError.onError = (details) {
        unawaited(
          instance.recordError(
            details.exception,
            details.stack ?? StackTrace.current,
            fatal: true,
          ),
        );
        FlutterError.presentError(details);
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        unawaited(instance.recordError(error, stack, fatal: true));
        return true;
      };

      debugPrint('Telemetry: $status');
    } catch (error) {
      instance = const NoopTelemetry();
      enabled = false;
      status = 'Firebase tidak aktif: $error';
      debugPrint('Telemetry: $status');
    }
  }

  static FirebaseOptions? _optionsFromEnvironment() {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const messagingSenderId = String.fromEnvironment(
      'FIREBASE_MESSAGING_SENDER_ID',
    );
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

    if (apiKey.isEmpty ||
        appId.isEmpty ||
        messagingSenderId.isEmpty ||
        projectId.isEmpty) {
      return null;
    }

    return const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
    );
  }
}
