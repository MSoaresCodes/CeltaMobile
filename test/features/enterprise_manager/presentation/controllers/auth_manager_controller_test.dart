import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/enterprise_manager/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/enterprise_manager/providers.dart';
import 'package:faker/faker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late AuthManagerRepositorySpy mockAuthManagerRepository;

  late String email;
  late String password;
  late SupabaseUserEntity user;

  setUp(() {
    mockAuthManagerRepository = AuthManagerRepositorySpy();

    password = faker.internet.password();
    email = faker.internet.email();
    user = EntityFactory.makeSupabaseUserEntity(email: email);
    when(
      () => mockAuthManagerRepository.login(email, password),
    ).thenAnswer((_) async => user);
    when(mockAuthManagerRepository.logout).thenAnswer((_) async {});
  });

  ProviderContainer makeProviderContainer() {
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        authManagerRepositoryProvider.overrideWithValue(
          mockAuthManagerRepository,
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('AuthManagerController login', () {
    test('should emit [loading, data(null)] on success', () async {
      final container = makeProviderContainer();

      await container.read(authManagerControllerProvider.future);

      final states = <AsyncValue<void>>[];
      container.listen(
        authManagerControllerProvider,
        (_, next) => states.add(next),
      );

      final response = await container
          .read(authManagerControllerProvider.notifier)
          .login(email, password);

      expect(response, user);
      expect(states, [isA<AsyncLoading>(), isA<AsyncData>()]);
      verify(() => mockAuthManagerRepository.login(email, password)).called(1);
    });
    test('should emit [loading, error] on failure', () async {
      final container = makeProviderContainer();

      await container.read(authManagerControllerProvider.future);

      final states = <AsyncValue<void>>[];
      container.listen(
        authManagerControllerProvider,
        (_, next) => states.add(next),
      );

      when(
        () => mockAuthManagerRepository.login(email, password),
      ).thenThrow(Exception());

      final value = await container
          .read(authManagerControllerProvider.notifier)
          .login(email, password);

      expect(value, isNull);
      expect(states, [isA<AsyncLoading>(), isA<AsyncError>()]);
      verify(() => mockAuthManagerRepository.login(email, password)).called(1);
    });
  });

  group('Logout', () {
    test('finishes sign-out after the controller is disposed', () async {
      final container = makeProviderContainer();
      final subscription = container.listen(
        authManagerControllerProvider,
        (_, _) {},
      );
      await container.read(authManagerControllerProvider.future);
      final pending = Completer<void>();
      when(mockAuthManagerRepository.logout).thenAnswer((_) => pending.future);
      final result = container
          .read(authManagerControllerProvider.notifier)
          .logout();
      subscription.close();
      await container.pump();
      expect(container.exists(authManagerControllerProvider), isFalse);
      pending.complete();
      await expectLater(result, completes);
    });
    test('waits for sign-out and reports an asynchronous failure', () async {
      final container = makeProviderContainer();
      container.listen(authManagerControllerProvider, (_, _) {});
      await container.read(authManagerControllerProvider.future);
      final pending = Completer<void>();
      when(mockAuthManagerRepository.logout).thenAnswer((_) => pending.future);
      final result = container
          .read(authManagerControllerProvider.notifier)
          .logout();
      await container.pump();
      expect(container.read(authManagerControllerProvider).isLoading, isTrue);
      final error = StateError('offline');
      pending.completeError(error);
      await result;
      expect(container.read(authManagerControllerProvider).error, same(error));
    });
    test('should call the repository correctly', () async {
      final container = makeProviderContainer();
      await container.read(authManagerControllerProvider.future);

      await container.read(authManagerControllerProvider.notifier).logout();

      verify(() => mockAuthManagerRepository.logout()).called(1);
    });
  });
}
