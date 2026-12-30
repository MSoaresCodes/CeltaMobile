import 'package:celta_inventario/core/data/datasource/user_session/user_session.dart';
import 'package:celta_inventario/features/home/data/datasource/datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../mocks/mocks.dart';

class _Session extends Mock implements ILocalUserSessionDatasource {}

class _Box extends Fake implements Box {
  final stored = <String, dynamic>{};
  bool failWrites = false;

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) =>
      stored[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, dynamic value) async {
    if (failWrites) throw StateError('write failed');
    stored[key as String] = value;
  }
}

void main() {
  const submitted = 'app_feedback_submitted';
  const installation = 'installation-1';
  late _Box box;
  late _Session session;
  late MockSupabaseDatabaseService client;
  late AppFeedbackDatasource sut;

  Future<bool> lookup() => client.rpc<bool>(
    'has_app_feedback',
    params: {'p_installation_id': installation},
  );
  Future<void> submit(int score, String comment) => client.rpc<void>(
    'submit_app_feedback',
    params: {
      'p_installation_id': installation,
      'p_score': score,
      'p_comment': comment,
    },
  );

  void setInstallTime(DateTime? time) => PackageInfo.setMockInitialValues(
    appName: 'Celta Mobile',
    packageName: 'test',
    version: '1',
    buildNumber: '1',
    buildSignature: '',
    installTime: time,
  );

  setUp(() {
    box = _Box();
    session = _Session();
    when(
      () => session.getOrCreateInstallationId(),
    ).thenAnswer((_) async => installation);
    client = MockSupabaseDatabaseService();
    sut = AppFeedbackDatasource(box, session, client);
    setInstallTime(null);
  });

  test('installedAt prefers the platform date over first seen', () async {
    final date = DateTime.utc(2025);
    box.stored['app_feedback_first_seen'] = DateTime.utc(2026);
    setInstallTime(date);
    expect(await sut.installedAt(), date);
  });

  test(
    'installedAt persists and reuses the first visit without a platform date',
    () async {
      final before = DateTime.now();
      final first = await sut.installedAt();
      expect(first.isBefore(before), isFalse);
      expect(first.isAfter(DateTime.now()), isFalse);
      expect(box.stored['app_feedback_first_seen'], first);
      box.failWrites = true;
      expect(await sut.installedAt(), first);
    },
  );

  test('installedAt propagates first visit storage failures', () async {
    box.failWrites = true;
    await expectLater(sut.installedAt(), throwsStateError);
  });

  test('readPause defaults to no dismissals and no deadline', () {
    expect(sut.readPause(), (count: 0, until: null));
  });

  test('savePause persists both fields for readPause', () async {
    final until = DateTime.utc(2030);
    await sut.savePause(5, until);
    expect(sut.readPause(), (count: 5, until: until));
  });

  test('savePause propagates storage failures', () async {
    box.failWrites = true;
    await expectLater(sut.savePause(1, DateTime.utc(2030)), throwsStateError);
  });

  for (final value in [true, false]) {
    test(
      'hasFeedback uses cached $value without session or RPC calls',
      () async {
        box.stored[submitted] = value;
        expect(await sut.hasFeedback(), value);
        verifyNever(() => session.getOrCreateInstallationId());
        verifyZeroInteractions(client);
      },
    );

    test('hasFeedback fetches $value only once on a cache miss', () async {
      when(lookup).thenAnswer((_) async => value);
      expect(await sut.hasFeedback(), value);
      expect(box.stored[submitted], value);
      expect(await sut.hasFeedback(), value);
      verify(lookup).called(1);
    });
  }

  test(
    'hasFeedback retries after a failed lookup without caching a result',
    () async {
      when(lookup).thenThrow(StateError('offline'));
      await expectLater(sut.hasFeedback(), throwsStateError);
      expect(box.stored.containsKey(submitted), isFalse);
      when(lookup).thenAnswer((_) async => false);
      expect(await sut.hasFeedback(), isFalse);
      verify(lookup).called(2);
    },
  );

  for (final comment in ['  Good  ', '   ']) {
    test(
      'submit trims "$comment" and replaces cached false on success',
      () async {
        box.stored[submitted] = false;
        Future<void> send() => submit(5, comment.trim());
        when(send).thenAnswer((_) async {});
        await sut.submit(5, comment);
        expect(await sut.hasFeedback(), isTrue);
        verify(send).called(1);
        verifyNoMoreInteractions(client);
      },
    );
  }

  test('submit preserves the previous cache on RPC failure', () async {
    box.stored[submitted] = false;
    when(() => submit(1, '')).thenThrow(StateError('offline'));
    await expectLater(sut.submit(1, ''), throwsStateError);
    expect(box.stored[submitted], isFalse);
  });
}
