// lib/core/telemetry/telemetry_provider.dart
// Default is a no-op so tests and unconfigured builds never touch Firebase.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'telemetry.dart';

final telemetryProvider = Provider<Telemetry>((ref) => const NoopTelemetry());
