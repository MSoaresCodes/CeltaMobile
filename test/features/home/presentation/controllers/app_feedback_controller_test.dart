import 'dart:async';

import 'package:celta_inventario/features/home/domain/repository/repository.dart';
import 'package:celta_inventario/features/home/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/home/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements IAppFeedbackRepository {}

void main() {
  late _Repository repository;
  late ProviderContainer container;
  final provider = appFeedbackControllerProvider;
  AppFeedbackController controller() => container.read(provider.notifier);
  AppFeedbackState? current() => container.read(provider).value;

  setUp(() {
    repository = _Repository();
    when(repository.shouldAsk).thenAnswer((_) async => true);
    container = ProviderContainer(
      overrides: [appFeedbackRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  Future<void> start() async {
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
  }

  test('build hides feedback when ineligible', () async {
    when(repository.shouldAsk).thenAnswer((_) async => false);
    await start();
    expect(current(), isNull);
  });

  test('build exposes lookup failure without a visible card', () async {
    when(
      repository.shouldAsk,
    ).thenAnswer((_) async => throw StateError('offline'));
    await expectLater(start(), throwsStateError);
    expect(current(), isNull);
  });

  test('selectScore accepts values from 1 through 5 only', () async {
    await start();
    expect(current()!.score, isNull);
    for (final score in [1, 2, 3, 4, 5]) {
      controller().selectScore(score);
      expect(current()!.score, score);
    }
    controller().selectScore(0);
    controller().selectScore(6);
    expect(current()!.score, 5);
  });

  test('submit requires a score', () async {
    await start();
    expect(await controller().submit(''), isFalse);
    verify(repository.shouldAsk).called(1);
    verifyNoMoreInteractions(repository);
  });

  test(
    'submit keeps the score and accepts an edited comment on retry',
    () async {
      await start();
      controller().selectScore(3);
      when(
        () => repository.submit(3, 'first'),
      ).thenThrow(StateError('offline'));
      expect(await controller().submit('first'), isFalse);
      expect(current()!.score, 3);
      expect(current()!.action.hasError, isTrue);
      when(() => repository.submit(3, 'second')).thenAnswer((_) async {});
      expect(await controller().submit('second'), isTrue);
      expect(current(), isNull);
      verify(() => repository.submit(3, 'first')).called(1);
      verify(() => repository.submit(3, 'second')).called(1);
    },
  );

  test('submit locks selection and prevents concurrent actions', () async {
    await start();
    final pending = Completer<void>();
    when(() => repository.submit(5, '')).thenAnswer((_) => pending.future);
    controller().selectScore(5);
    final saving = controller().submit('');
    expect(current()!.action.isLoading, isTrue);
    controller().selectScore(1);
    expect(current()!.score, 5);
    expect(await controller().submit(''), isFalse);
    await controller().postpone(dismiss: true);
    verifyNever(() => repository.postpone(dismiss: true));
    pending.complete();
    expect(await saving, isTrue);
    verify(() => repository.submit(5, '')).called(1);
    expect(current(), isNull);
  });

  for (final dismiss in [true, false]) {
    test('postpone hides the card after saving dismiss=$dismiss', () async {
      await start();
      when(
        () => repository.postpone(dismiss: dismiss),
      ).thenAnswer((_) async {});
      await controller().postpone(dismiss: dismiss);
      expect(current(), isNull);
      verify(() => repository.postpone(dismiss: dismiss)).called(1);
    });
  }

  test('postpone keeps the card visible on failure', () async {
    await start();
    when(
      () => repository.postpone(dismiss: false),
    ).thenThrow(StateError('storage'));
    await controller().postpone(dismiss: false);
    expect(current()!.action.hasError, isTrue);
  });
}
