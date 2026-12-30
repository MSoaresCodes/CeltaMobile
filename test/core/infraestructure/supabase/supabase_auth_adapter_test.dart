import 'dart:async';

import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/infraestructure/infrastructure.dart';
import 'package:celta_inventario/core/providers/supabase/supabase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../mocks/mocks.dart';

class _Auth extends Mock implements GoTrueClient {}

class _Client extends Mock implements SupabaseClient {}

void main() {
  const email = 'admin@example.com';
  const password = 'test-password';
  final entity = EntityFactory.makeSupabaseUserEntity(email: email);
  User makeUser({String id = '1', String? address = email}) => User(
    id: id,
    email: address,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2025-01-01',
  );
  Session makeSession(User user) =>
      Session(accessToken: 'token', tokenType: 'bearer', user: user);
  final user = makeUser();
  late _Auth auth;
  late SupabaseAuthAdapter adapter;
  setUp(() {
    auth = _Auth();
    adapter = SupabaseAuthAdapter(auth);
  });
  Future<AuthResponse> login() =>
      auth.signInWithPassword(email: email, password: password);
  test('provider uses auth from the shared Supabase client', () {
    final client = _Client();
    when(() => client.auth).thenReturn(auth);
    when(() => auth.currentUser).thenReturn(user);
    final container = ProviderContainer.test(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    expect(container.read(supabaseAuthServiceProvider).currentUser, entity);
  });
  test('currentUser preserves null users and users without email', () {
    when(() => auth.currentUser).thenReturn(null);
    expect(adapter.currentUser, isNull);
    when(() => auth.currentUser).thenReturn(makeUser(address: null));
    expect(
      adapter.currentUser,
      EntityFactory.makeSupabaseUserEntity(email: null),
    );
  });
  test('hasSession checks session presence independently of the user', () {
    when(() => auth.currentSession).thenReturn(null);
    expect(adapter.hasSession, isFalse);
    when(() => auth.currentSession).thenReturn(makeSession(user));
    expect(adapter.hasSession, isTrue);
  });
  test(
    'signInWithPassword forwards credentials and maps the session user',
    () async {
      when(
        login,
      ).thenAnswer((_) async => AuthResponse(session: makeSession(user)));
      expect(
        await adapter.signInWithPassword(email: email, password: password),
        entity,
      );
      verify(login).called(1);
    },
  );
  test('signInWithPassword preserves a missing user', () async {
    when(login).thenAnswer((_) async => AuthResponse());
    expect(
      await adapter.signInWithPassword(email: email, password: password),
      isNull,
    );
  });
  test('signInWithPassword propagates rejected credentials', () async {
    const error = AuthException(
      'invalid credentials',
      code: 'invalid_credentials',
      statusCode: '400',
    );
    when(login).thenAnswer((_) async => throw error);
    await expectLater(
      adapter.signInWithPassword(email: email, password: password),
      throwsA(
        isA<SupabaseServiceException>()
            .having((e) => e.code, 'code', 'invalid_credentials')
            .having((e) => e.statusCode, 'status', 400),
      ),
    );
  });
  test('signOut delegates once', () async {
    when(() => auth.signOut()).thenAnswer((_) async {});
    await adapter.signOut();
    verify(() => auth.signOut()).called(1);
  });
  test('refreshSession awaits the SDK response', () async {
    when(
      () => auth.refreshSession(),
    ).thenAnswer((_) async => AuthResponse(session: makeSession(user)));
    await adapter.refreshSession();
    verify(() => auth.refreshSession()).called(1);
  });
  test(
    'refreshSession propagates an expired session without retrying',
    () async {
      const error = AuthException('session expired');
      when(() => auth.refreshSession()).thenAnswer((_) async => throw error);
      await expectLater(
        adapter.refreshSession(),
        throwsA(
          isA<SupabaseServiceException>()
              .having((e) => e.code, 'code', 'authentication_error')
              .having((e) => e.message, 'message', 'session expired'),
        ),
      );
      verify(() => auth.refreshSession()).called(1);
    },
  );
  test(
    'onAuthStateChange keeps distinct users with equal emails and collapses repeated sessions',
    () async {
      final session = makeSession(user);
      final events = Stream<AuthState>.fromIterable([
        const AuthState(AuthChangeEvent.initialSession, null),
        AuthState(AuthChangeEvent.signedIn, session),
        AuthState(AuthChangeEvent.tokenRefreshed, session),
        AuthState(AuthChangeEvent.signedIn, makeSession(makeUser(id: '2'))),
        const AuthState(AuthChangeEvent.signedOut, null),
        const AuthState(AuthChangeEvent.signedOut, null),
      ]);
      when(() => auth.onAuthStateChange).thenAnswer((_) => events);
      expect(await adapter.onAuthStateChange.toList(), [
        null,
        entity,
        entity,
        null,
      ]);
    },
  );
  test(
    'onAuthStateChange forwards errors and cancels the SDK subscription',
    () async {
      final events = StreamController<AuthState>();
      addTearDown(events.close);
      when(() => auth.onAuthStateChange).thenAnswer((_) => events.stream);
      final failure = StateError('offline');
      final result = expectLater(
        adapter.onAuthStateChange.first,
        throwsA(same(failure)),
      );
      events.addError(failure);
      await result;
      expect(events.hasListener, isFalse);
    },
  );
  test('signOut maps auth errors without retrying', () async {
    when(() => auth.signOut()).thenAnswer(
      (_) async => throw const AuthException('expired', statusCode: '401'),
    );
    await expectLater(
      adapter.signOut(),
      throwsA(
        isA<SupabaseServiceException>().having(
          (e) => e.statusCode,
          'status',
          401,
        ),
      ),
    );
    verify(() => auth.signOut()).called(1);
  });
  test(
    'onAuthStateChange maps SDK errors and continues delivering events',
    () async {
      final events = StreamController<AuthState>();
      when(() => auth.onAuthStateChange).thenAnswer((_) => events.stream);
      final check = expectLater(
        adapter.onAuthStateChange,
        emitsInOrder([
          emitsError(
            isA<SupabaseServiceException>().having(
              (e) => e.code,
              'code',
              'expired',
            ),
          ),
          isNull,
          emitsDone,
        ]),
      );
      events.addError(const AuthException('expired', code: 'expired'));
      events.add(const AuthState(AuthChangeEvent.signedOut, null));
      await events.close();
      await check;
    },
  );
}
