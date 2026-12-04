import 'dart:async';

import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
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
  final insert = ValidityEntityFactory.makeInsertRequest();
  final update = ValidityEntityFactory.makeUpdateRequest();
  final deletion = ValidityEntityFactory.makeDeletion();
  final criteria = ValidityEntityFactory.makeSearch([8]);
  final actions = validityActionsControllerProvider(criteria.enterpriseCode);
  final search = validitySearchControllerProvider(criteria.enterpriseCode);
  final records = [ValidityEntityFactory.makeRecord()];
  late _RepositoryMock repository;
  late ProviderContainer container;
  late ValidityActionsController controller;

  setUp(() {
    repository = _RepositoryMock();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        ecValidityRepositoryProvider.overrideWithValue(repository),
        ecRequestParamsProvider().overrideWith((ref) => params),
      ],
    );
    container.listen(actions, (_, _) {});
    controller = container.read(actions.notifier);
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) async => records);
    container.listen(search, (_, _) {});
    container.read(search.notifier).search(criteria);
  });

  test(
    'insert reloads the current filters and ignores concurrent writes',
    () async {
      final pending = Completer<void>();
      final filtered = ValidityEntityFactory.makeSearch([9]);
      await container.read(search.future);
      when(
        () => repository.insertProduct(params: params, request: insert),
      ).thenAnswer((_) async {
        await pending.future;
        return records;
      });
      when(
        () => repository.search(params: params, criteria: filtered),
      ).thenAnswer((_) async => []);

      final write = controller.insertProduct(insert.rows);
      expect(container.read(actions).isLoading, isTrue);
      expect(container.read(search).requireValue, records);
      await controller.insertProduct(insert.rows);
      await controller.deleteProduct(deletion.productPackingCode);
      verifyNever(
        () => repository.deleteProduct(params: params, group: deletion),
      );
      container.read(search.notifier).search(filtered);
      await container.read(search.future);

      pending.complete();
      await write;
      await container.read(search.future);

      expect(container.read(actions).hasValue, isTrue);
      verify(
        () => repository.insertProduct(params: params, request: insert),
      ).called(1);
      verify(
        () => repository.search(params: params, criteria: filtered),
      ).called(2);
    },
  );

  test(
    'update reloads the original query and keeps a successful write on refresh error',
    () async {
      container.listen(search, (_, _) {});
      await container.read(search.future);
      when(
        () => repository.update(params: params, request: update),
      ).thenAnswer((_) async => records);
      when(
        () => repository.search(params: params, criteria: criteria),
      ).thenAnswer((_) async => throw HttpError.serverError);

      await controller.updateRecords(update.rows);

      await expectLater(
        container.read(search.future),
        throwsA(HttpError.serverError),
      );
      expect(container.read(actions).hasValue, isTrue);
      verify(
        () => repository.update(params: params, request: update),
      ).called(1);
      verify(
        () => repository.search(params: params, criteria: criteria),
      ).called(2);
    },
  );

  test(
    'delete reloads the search scoped to the requested enterprise',
    () async {
      container.listen(search, (_, _) {});
      await container.read(search.future);
      when(
        () => repository.deleteProduct(params: params, group: deletion),
      ).thenAnswer((_) async {});
      when(
        () => repository.search(params: params, criteria: criteria),
      ).thenAnswer((_) async => []);

      await controller.deleteProduct(deletion.productPackingCode);

      expect(await container.read(search.future), isEmpty);
      expect(container.read(actions).hasValue, isTrue);
      verify(
        () => repository.deleteProduct(params: params, group: deletion),
      ).called(1);
      verify(
        () => repository.search(params: params, criteria: criteria),
      ).called(2);
    },
  );

  test(
    'failed writes expose the permission error and keep existing search results',
    () async {
      container.listen(search, (_, _) {});
      await container.read(search.future);
      when(
        () => repository.deleteProduct(params: params, group: deletion),
      ).thenAnswer((_) async => throw HttpError.unauthorized);

      await controller.deleteProduct(deletion.productPackingCode);
      await container.pump();

      expect(container.read(actions).error, HttpError.unauthorized);
      expect(container.read(search).requireValue, records);
      verify(
        () => repository.search(params: params, criteria: criteria),
      ).called(1);
    },
  );
}
