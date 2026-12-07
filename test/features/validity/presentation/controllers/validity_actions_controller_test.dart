import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/validity/domain/repository/repository.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:celta_inventario/localization/localization.dart';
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
  final product = records.single;
  final drafts = validityDraftsControllerProvider(
    product.enterpriseCode,
    product.productCode,
    product.productPackingCode,
  );
  final productUpdate = ValidityEntityFactory.makeUpdateRequest(
    rows: [ValidityEntityFactory.makeUpdate(record: product, observations: '')],
  );
  final productInsert = ValidityEntityFactory.makeInsertRequest(
    rows: [ValidityEntityFactory.makeInsert(observations: '')],
  );
  late _RepositoryMock repository;
  late ProviderContainer container;
  late ValidityActionsController controller;
  BsResource? deniedResource;

  setUp(() {
    deniedResource = null;
    repository = _RepositoryMock();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        ecValidityRepositoryProvider.overrideWithValue(repository),
        ecRequestParamsProvider().overrideWith((ref) => params),
        canAccessResourceStateControllerProvider(
          .generic,
          .validityUpdate,
        ).overrideWithBuild((_, _) => deniedResource != .validityUpdate),
        canAccessResourceStateControllerProvider(
          .generic,
          .validityInsert,
        ).overrideWithBuild((_, _) => deniedResource != .validityInsert),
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

  void openMixedDrafts() {
    container.listen(drafts, (_, _) {});
    final editor = container.read(drafts.notifier);
    editor.open(records);
    editor.addRow();
    final rows = container.read(drafts)!;
    editor.updateRow(
      0,
      rows.first.copyWith(
        date: productUpdate.rows.single.validityDate,
        notes: '',
      ),
    );
    editor.updateRow(
      1,
      rows.last.copyWith(
        date: productInsert.rows.single.validityDate,
        quantityText: '0,125',
      ),
    );
  }

  Future<bool> saveMixedDrafts() => controller.saveProductRows(
    productCode: product.productCode,
    productPackingCode: product.productPackingCode,
  );

  test('saving mixed drafts writes both batches and refreshes once', () async {
    await container.read(search.future);
    openMixedDrafts();
    when(
      () => repository.update(params: params, request: productUpdate),
    ).thenAnswer((_) async => records);
    when(
      () => repository.insertProduct(params: params, request: productInsert),
    ).thenAnswer((_) async => records);

    expect(await saveMixedDrafts(), isTrue);
    await container.read(search.future);

    expect(container.read(actions).hasValue, isTrue);
    verifyInOrder([
      () => repository.update(params: params, request: productUpdate),
      () => repository.insertProduct(params: params, request: productInsert),
      () => repository.search(params: params, criteria: criteria),
    ]);
  });

  test('saving mixed drafts reports a failed update', () async {
    await container.read(search.future);
    openMixedDrafts();
    when(
      () => repository.update(params: params, request: productUpdate),
    ).thenAnswer((_) async => throw HttpError.serverError);
    when(
      () => repository.insertProduct(params: params, request: productInsert),
    ).thenAnswer((_) async => records);

    expect(await saveMixedDrafts(), isFalse);

    expect(container.read(actions).error, HttpError.serverError);
    expect(container.read(search).requireValue, records);
    expect(container.read(drafts), hasLength(2));
  });

  for (final resource in [
    BsResource.validityUpdate,
    BsResource.validityInsert,
  ]) {
    test(
      'saving mixed drafts requires ${resource.name} before writing',
      () async {
        deniedResource = resource;
        await container.read(search.future);
        openMixedDrafts();

        expect(await saveMixedDrafts(), isFalse);
        expect(
          parseErrorMessage(container.read(actions).error),
          defaultLocalizations.yourUserDoesNotHavePermissionToPerformThisAction,
        );
        verifyNever(
          () => repository.update(params: params, request: productUpdate),
        );
        verifyNever(
          () =>
              repository.insertProduct(params: params, request: productInsert),
        );
      },
    );
  }

  test('deleteRecord sends only the selected validity code', () async {
    await container.read(search.future);
    final codes = [records.single.code];
    when(
      () => repository.deleteRecords(
        params: params,
        enterpriseCode: criteria.enterpriseCode,
        codes: codes,
      ),
    ).thenAnswer((_) async {});

    await controller.deleteRecord(codes.single);

    expect(container.read(actions).hasValue, isTrue);
    verify(
      () => repository.deleteRecords(
        params: params,
        enterpriseCode: criteria.enterpriseCode,
        codes: codes,
      ),
    ).called(1);
  });

  test('bulk deletion sends distinct codes for the main product', () async {
    final first = records.single;
    final second = ValidityEntityFactory.makeRecord(code: 16, packingCode: 9);
    final other = ValidityEntityFactory.makeRecord(code: 17, productCode: 5);
    when(
      () => repository.search(params: params, criteria: criteria),
    ).thenAnswer((_) async => [first, other, second, first]);
    await container.read(search.future);

    final codes = [first.code, second.code];
    when(
      () => repository.deleteRecords(
        params: params,
        enterpriseCode: criteria.enterpriseCode,
        codes: codes,
      ),
    ).thenAnswer((_) async => throw HttpError.serverError);

    await controller.deleteAllProductRecords(first.productCode);
    await container.read(search.future);

    expect(container.read(actions).error, HttpError.serverError);
    verify(
      () => repository.deleteRecords(
        params: params,
        enterpriseCode: criteria.enterpriseCode,
        codes: codes,
      ),
    ).called(1);
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(2);
  });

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
