import 'package:celta_inventario/features/home/data/datasource/datasource.dart';
import 'package:celta_inventario/features/home/data/repository/repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Source extends Mock implements IAppFeedbackDatasource {
  final pauses = <({int count, DateTime until})>[];
  bool failPause = false;

  @override
  Future<void> savePause(int count, DateTime until) async {
    if (failPause) throw StateError('storage unavailable');
    pauses.add((count: count, until: until));
  }
}

void main() {
  late _Source source;
  late AppFeedbackRepositoryImpl sut;

  void pause(int count, [DateTime? until]) {
    when(() => source.readPause()).thenReturn((count: count, until: until));
  }

  setUp(() {
    source = _Source();
    sut = AppFeedbackRepositoryImpl(source);
    pause(0);
    final installed = DateTime.now().subtract(const Duration(days: 30));
    when(() => source.installedAt()).thenAnswer((_) async => installed);
  });

  test(
    'shouldAsk stops at five dismissals even after the pause expires',
    () async {
      pause(5, DateTime.now().subtract(const Duration(days: 1)));
      expect(await sut.shouldAsk(), isFalse);
      verifyNever(() => source.installedAt());
      verifyNever(() => source.hasFeedback());
    },
  );

  test('shouldAsk skips lookup during an active pause', () async {
    pause(0, DateTime.now().add(const Duration(days: 1)));
    expect(await sut.shouldAsk(), isFalse);
    verifyNever(() => source.hasFeedback());
  });

  test('shouldAsk skips lookup at 29 days since installation', () async {
    when(() => source.installedAt()).thenAnswer(
      (_) async => DateTime.now().subtract(const Duration(days: 29)),
    );
    expect(await sut.shouldAsk(), isFalse);
    verifyNever(() => source.hasFeedback());
  });

  for (final submitted in [true, false]) {
    test(
      'shouldAsk checks feedback at 30 days with an expired pause when submitted is $submitted',
      () async {
        pause(4, DateTime.now().subtract(const Duration(minutes: 1)));
        when(() => source.hasFeedback()).thenAnswer((_) async => submitted);
        expect(await sut.shouldAsk(), !submitted);
        verify(() => source.hasFeedback()).called(1);
      },
    );
  }

  test('shouldAsk propagates lookup errors', () async {
    when(() => source.hasFeedback()).thenThrow(StateError('offline'));
    await expectLater(sut.shouldAsk(), throwsStateError);
  });

  for (final dismiss in [true, false]) {
    test(
      'postpone saves the correct count and delay for dismiss=$dismiss',
      () async {
        pause(4);
        final delay = Duration(days: dismiss ? 1 : 7);
        final earliest = DateTime.now().add(delay);
        await sut.postpone(dismiss: dismiss);
        final latest = DateTime.now().add(delay);
        final saved = source.pauses.single;
        expect(saved.count, dismiss ? 5 : 4);
        expect(saved.until.isBefore(earliest), isFalse);
        expect(saved.until.isAfter(latest), isFalse);
      },
    );
  }

  test('postpone propagates storage failures', () async {
    source.failPause = true;
    await expectLater(sut.postpone(dismiss: true), throwsStateError);
  });

  test('submit forwards the score and original comment exactly once', () async {
    when(() => source.submit(4, ' Nice ')).thenAnswer((_) async {});
    await sut.submit(4, ' Nice ');
    verify(() => source.submit(4, ' Nice ')).called(1);
  });

  test('submit propagates datasource failures', () async {
    when(
      () => source.submit(1, ''),
    ).thenAnswer((_) async => throw StateError('offline'));
    await expectLater(sut.submit(1, ''), throwsStateError);
  });
}
