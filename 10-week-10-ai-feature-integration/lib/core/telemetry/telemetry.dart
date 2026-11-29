// lib/core/telemetry/telemetry.dart
// Thin telemetry boundary so the app can run with or without Firebase.

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class TelemetryEvents {
  const TelemetryEvents._();

  static const noteCreated = 'note_created';
  static const noteDeleted = 'note_deleted';
}

abstract interface class Telemetry {
  Future<void> logEvent(String name, {Map<String, Object>? parameters});

  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  });
}

class NoopTelemetry implements Telemetry {
  const NoopTelemetry();

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) async {}
}

class FirebaseTelemetry implements Telemetry {
  FirebaseTelemetry({
    FirebaseAnalytics? analytics,
    FirebaseCrashlytics? crashlytics,
  }) : _analytics = analytics ?? FirebaseAnalytics.instance,
       _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseAnalytics _analytics;
  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (error) {
      debugPrint('Telemetry: gagal mencatat event "$name" ($error).');
    }
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) async {
    try {
      await _crashlytics.recordError(error, stack, fatal: fatal);
    } catch (reportError) {
      debugPrint('Telemetry: gagal mengirim error ($reportError).');
    }
  }
}
