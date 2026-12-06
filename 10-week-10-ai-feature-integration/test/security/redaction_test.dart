// test/security/redaction_test.dart
// Unit tests for the log/telemetry redaction helper.

import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/security/redaction.dart';

void main() {
  group('redactSensitive –', () {
    test('menyamarkan Google API key', () {
      final fakeKey = 'AIza${'A' * 35}';
      final input = 'request gagal untuk key $fakeKey';
      final output = redactSensitive(input);

      expect(output, contains(redactedPlaceholder));
      expect(output, isNot(contains(fakeKey)));
    });

    test('menyamarkan bearer token dan JWT', () {
      const input =
          'Authorization: Bearer abc.def.ghi\n'
          'token=eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.signature';
      final output = redactSensitive(input);

      expect(output, isNot(contains('abc.def.ghi')));
      expect(output, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
      expect(output, contains(redactedPlaceholder));
    });

    test('menyamarkan pasangan key-value sensitif', () {
      const input = 'GET /v1/chat?api_key=super-secret&x=1';
      final output = redactSensitive(input);

      expect(output, isNot(contains('super-secret')));
      expect(output, contains('api_key=$redactedPlaceholder'));
    });

    test('menyamarkan email, NIK, dan nomor telepon', () {
      const input =
          'User 3507123456780001, email mahasiswa@kampus.ac.id, '
          'telepon 081234567890.';
      final output = redactSensitive(input);

      expect(output, isNot(contains('3507123456780001')));
      expect(output, isNot(contains('mahasiswa@kampus.ac.id')));
      expect(output, isNot(contains('081234567890')));
      expect(output, contains('[NIK_REDACTED]'));
      expect(output, contains('[EMAIL_REDACTED]'));
      expect(output, contains('[PHONE_REDACTED]'));
    });

    test('mempertahankan teks yang tidak sensitif', () {
      const input = 'RenderFlex overflowed by 19 pixels on the bottom.';
      expect(redactSensitive(input), input);
    });

    test('mengembalikan string kosong apa adanya', () {
      expect(redactSensitive(''), '');
    });
  });
}
