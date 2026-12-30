import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/enterprise_manager/data/datasource/datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  const email = 'admin@example.com';
  const password = 'test-password';
  final user = EntityFactory.makeSupabaseUserEntity(email: email);
  late MockSupabaseAuthService source;
  late AuthManagerDatasource sut;
  setUp(() {
    source = MockSupabaseAuthService();
    sut = AuthManagerDatasource(source);
  });
  Future<SupabaseUserEntity?> login() =>
      source.signInWithPassword(email: email, password: password);
  Future<void> logout() => source.signOut();
  SupabaseUserEntity? current() => source.currentUser;
  test('login forwards credentials and returns the user', () async {
    when(login).thenAnswer((_) async => user);
    expect(await sut.login(email, password), same(user));
    verify(login).called(1);
  });
  test('login preserves a missing user', () async {
    when(login).thenAnswer((_) async => null);
    expect(await sut.login(email, password), isNull);
  });
  test('login propagates failures', () async {
    when(login).thenAnswer((_) async => throw StateError('failed'));
    await expectLater(sut.login(email, password), throwsStateError);
  });
  test('logout signs out once', () async {
    when(logout).thenAnswer((_) async {});
    await sut.logout();
    verify(logout).called(1);
  });
  test('logout propagates failures', () async {
    when(logout).thenAnswer((_) async => throw StateError('failed'));
    await expectLater(sut.logout(), throwsStateError);
  });
  test('getCurrentUser reflects sign-out', () {
    when(current).thenReturn(user);
    expect(sut.getCurrentUser(), same(user));
    when(current).thenReturn(null);
    expect(sut.getCurrentUser(), isNull);
  });
  test('onAuthStateChange forwards the source stream', () {
    final events = Stream<SupabaseUserEntity?>.fromIterable([user, null]);
    when(() => source.onAuthStateChange).thenAnswer((_) => events);
    expect(sut.onAuthStateChange, same(events));
  });
}
