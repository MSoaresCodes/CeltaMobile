import 'dart:async';

import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/domain/repository/repository.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/riverpod.dart';

import '../../../../mocks/mocks.dart';
import '../../domain/entities/entities.dart';

class _RepositoryMock extends Mock implements IEcValidityRepository {}

void main() {
  final params = EntityFactory.makeEcRequestParams();
  final criteria = ValidityEntityFactory.makeSearch([8]);
  final changed = ValidityEntityFactory.makeSearch([9]);
  final otherEnterprise = ValidityEntityFactory.makeSearch([
    8,
  ], enterpriseCode: 91);
  final provider = validitySearchControllerProvider(criteria.enterpriseCode);
  late _RepositoryMock repository;
  late ProviderContainer container;

  setUp(() {
    repository = _RepositoryMock();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        ecValidityRepositoryProvider.overrideWithValue(repository),
        ecRequestParamsProvider().overrideWith((ref) => params),
      ],
    );
  });

  test(
    'loads using the submitted criteria and returns an empty result',
    () async {
      when(
        () => repository.search(params: params, criteria: criteria),
      ).thenAnswer((_) async => []);
      container.listen(provider, (_, _) {});

      expect(await container.read(provider.future), isEmpty);
      verifyZeroInteractions(repository);
      container.read(provider.notifier).search(criteria);
      expect(container.read(provider).isLoading, isTrue);
      expect(await container.read(provider.future), isEmpty);
      verify(
        () => repository.search(params: params, criteria: criteria),
      ).called(1);
    },
  );

  test('skips the repository when either validity date is missing', () async {
    container.listen(provider, (_, _) {});
    final controller = container.read(provider.notifier);

    controller.search(
      ValidityEntityFactory.makeSearch([8], omitInitialDate: true),
    );
    controller.search(
      ValidityEntityFactory.makeSearch([8], omitFinalDate: true),
    );

    expect(await container.read(provider.future), isEmpty);
    verifyZeroInteractions(repository);
  });

  test('exposes a search permission error', () async {
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) async => throw HttpError.unauthorized);
    container.listen(provider, (_, _) {});
    container.read(provider.notifier).search(criteria);

    await expectLater(
      container.read(provider.future),
      throwsA(HttpError.unauthorized),
    );
    expect(container.read(provider).error, HttpError.unauthorized);
  });

  test('isolates late results when filters or enterprise change', () async {
    final started = Completer<void>();
    final pending = Completer<List<BSFValidityRecordEntity>>();
    final first = [ValidityEntityFactory.makeRecord()];
    final filtered = [ValidityEntityFactory.makeRecord(packingCode: 9)];
    final other = [ValidityEntityFactory.makeRecord(enterpriseCode: 91)];
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) {
      started.complete();
      return pending.future;
    });
    when(
      () => repository.search(params: params, criteria: changed),
    ).thenAnswer((_) async => filtered);
    when(
      () => repository.search(params: params, criteria: otherEnterprise),
    ).thenAnswer((_) async => other);
    container.listen(provider, (_, _) {});
    final controller = container.read(provider.notifier);
    controller.search(criteria);
    expect(container.read(provider).isLoading, isTrue);
    await started.future;

    controller.search(changed);
    expect(await container.read(provider.future), filtered);
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);
    pending.complete(first);
    await container.pump();
    expect(container.read(provider).requireValue, filtered);

    controller.search(otherEnterprise);
    expect(await container.read(provider.future), filtered);
    final otherProvider = validitySearchControllerProvider(
      otherEnterprise.enterpriseCode,
    );
    container.listen(otherProvider, (_, _) {});
    container.read(otherProvider.notifier).search(otherEnterprise);
    expect(await container.read(otherProvider.future), other);
    expect(container.read(provider).requireValue, filtered);
    expect(container.read(provider.notifier), same(controller));
  });
}
