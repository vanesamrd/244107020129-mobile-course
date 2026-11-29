import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/telemetry/telemetry.dart';
import 'package:notes_app/core/telemetry/telemetry_provider.dart';
import 'package:notes_app/features/notes/presentation/notes_provider.dart';

import 'fakes/fake_notes_repository.dart';

class _CapturedEvent {
  const _CapturedEvent(this.name, this.parameters);

  final String name;
  final Map<String, Object>? parameters;
}

class _FakeTelemetry implements Telemetry {
  final List<_CapturedEvent> events = [];
  final List<String> errors = [];

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    events.add(_CapturedEvent(name, parameters));
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) async {
    errors.add(error.toString());
  }
}

void main() {
  ProviderContainer createContainer(_FakeTelemetry telemetry) {
    final container = ProviderContainer(
      overrides: [
        notesRepositoryProvider.overrideWithValue(FakeNotesRepository()),
        telemetryProvider.overrideWithValue(telemetry),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('Telemetry event –', () {
    test('mencatat note_created tanpa isi catatan', () async {
      final telemetry = _FakeTelemetry();
      final container = createContainer(telemetry);
      await container.read(notesProvider.future);

      await container
          .read(notesProvider.notifier)
          .addNote(
            title: 'Judul rahasia',
            body: 'Isi catatan yang tidak boleh dikirim',
          );

      expect(telemetry.events, hasLength(1));
      expect(telemetry.events.single.name, TelemetryEvents.noteCreated);
      expect(telemetry.events.single.parameters, {'screen_name': 'notes_home'});
      expect(
        telemetry.events.single.parameters.toString(),
        isNot(contains('rahasia')),
      );
      expect(
        telemetry.events.single.parameters.toString(),
        isNot(contains('Isi catatan')),
      );
    });

    test('mencatat note_deleted tanpa id atau isi catatan', () async {
      final telemetry = _FakeTelemetry();
      final container = createContainer(telemetry);
      await container.read(notesProvider.future);

      await container.read(notesProvider.notifier).deleteNote(42);

      expect(telemetry.events, hasLength(1));
      expect(telemetry.events.single.name, TelemetryEvents.noteDeleted);
      expect(telemetry.events.single.parameters, {'screen_name': 'notes_home'});
      expect(
        telemetry.events.single.parameters.toString(),
        isNot(contains('42')),
      );
    });

    test('default provider memakai NoopTelemetry', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(telemetryProvider), isA<NoopTelemetry>());
    });
  });
}
