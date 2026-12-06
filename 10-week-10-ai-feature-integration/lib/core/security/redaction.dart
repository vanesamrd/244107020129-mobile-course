// lib/core/security/redaction.dart
// Central helper for masking sensitive values before they reach logs,
// crash reports, or third-party telemetry.

const String redactedPlaceholder = '[REDACTED]';

final RegExp _googleApiKey = RegExp(r'AIza[0-9A-Za-z\-_]{35}');
final RegExp _bearerToken = RegExp(
  r'\bbearer\s+[A-Za-z0-9._\-]+',
  caseSensitive: false,
);
final RegExp _jwt = RegExp(
  r'eyJ[A-Za-z0-9_-]+\.eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+',
);
final RegExp _sensitiveKeyValue = RegExp(
  r'\b(api[_-]?key|access[_-]?token|refresh[_-]?token|token|secret|password|passwd)\b\s*[=:]\s*[^\s&,;]+',
  caseSensitive: false,
);
final RegExp _email = RegExp(r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}');
final RegExp _nik = RegExp(r'\b\d{16}\b');
final RegExp _phone = RegExp(r'(\+?62|0)8[1-9][0-9]{7,10}\b');

/// Masks common secret and personal-data patterns in [input].
///
/// This is a defence-in-depth helper, not a guarantee. Do not rely on it to
/// make arbitrary payloads safe: never log raw tokens or personal data in the
/// first place.
String redactSensitive(String input) {
  if (input.isEmpty) return input;

  var output = input;
  output = output.replaceAll(_googleApiKey, redactedPlaceholder);
  output = output.replaceAllMapped(
    _bearerToken,
    (match) => 'Bearer $redactedPlaceholder',
  );
  output = output.replaceAll(_jwt, redactedPlaceholder);
  output = output.replaceAllMapped(
    _sensitiveKeyValue,
    (match) => '${match.group(1)}=$redactedPlaceholder',
  );
  output = output.replaceAll(_email, '[EMAIL_REDACTED]');
  output = output.replaceAll(_nik, '[NIK_REDACTED]');
  output = output.replaceAllMapped(_phone, (match) => '[PHONE_REDACTED]');
  return output;
}
