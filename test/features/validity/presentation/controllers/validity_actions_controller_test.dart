import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/domain/repository/repository.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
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
    rows: [
      ValidityEntityFactory.makeUpdate(
        record: product,
        observations: '',
        validityDate: brasiliaToday(),
      ),
    ],
  );
  final productInsert = ValidityEntityFactory.makeInsertRequest(
    rows: [
      ValidityEntityFactory.makeInsert(
        observations: '',
        validityDate: brasiliaToday().add(const Duration(days: 1)),
      ),
    ],
  );
  late _RepositoryMock repository;
  late FakeAppUsageStateController usage;
  late ProviderContainer container;
  late ValidityActionsController controller;
  BsResource? deniedResource;

  setUp(() {
    deniedResource = null;
    repository = _RepositoryMock();
    usage = FakeAppUsageStateController();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        ecValidityRepositoryProvider.overrideWithValue(repository),
        appUsageStateControllerProvider.overrideWith(() => usage),
        canAccessResourceStateControllerProvider(
          .generic,
          .validityDelete,
        ).overrideWithBuild((_, _) => true),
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
      final today = brasiliaToday();
      final insert = ValidityEntityFactory.makeInsertRequest(
        enterpriseCode: criteria.enterpriseCode,
        rows: [
          ValidityEntityFactory.makeInsert(
            validityDate: today,
            observations: 'Counted',
          ),
        ],
      );
      final staged = validityAddProductsDraftsControllerProvider(
        criteria.enterpriseCode,
      );
      container.listen(staged, (_, _) {});
      container
          .read(staged.notifier)
          .addRow(
            EntityFactory.makeProductEntity(
              productCode: 4,
              productPackingCode: 8,
            ),
            ValidityRowDraft(
              null,
            ).copyWith(date: today, quantityText: '0,125', notes: 'Counted'),
          );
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

      final write = controller.insertAddProductsDrafts();
      expect(container.read(actions).isLoading, isTrue);
      expect(container.read(search).requireValue, records);
      expect(await controller.insertAddProductsDrafts(), isFalse);
      await controller.deleteProduct(deletion.productPackingCode);
      verifyNever(
        () => repository.deleteProduct(params: params, group: deletion),
      );
      container.read(search.notifier).search(filtered);
      await container.read(search.future);

      pending.complete();
      expect(await write, isTrue);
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
    final rows = container.read(drafts)!.rows;
    editor.updateRow(
      rows.first.copyWith(
        date: productUpdate.rows.single.validityDate,
        notes: '',
      ),
    );
    editor.updateRow(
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

  final batch = BSFValidityBatchSaveRequestEntity(
    enterpriseCode: product.enterpriseCode,
    productCode: product.productCode,
    productPackingCode: product.productPackingCode,
    inserts: productInsert.rows,
    updates: productUpdate.rows,
  );

  test('saving mixed drafts sends one batch and refreshes once', () async {
    await container.read(search.future);
    openMixedDrafts();
    final pending = Completer<void>();
    when(
      () => repository.saveBatch(params: params, request: batch),
    ).thenAnswer((_) => pending.future);

    final saving = saveMixedDrafts();
    expect(await saveMixedDrafts(), isFalse);
    expect(usage.lastUsageType, isNull);
    pending.complete();
    expect(await saving, isTrue);
    expect(usage.lastUsageType, UsageType.manageValidity);
    await container.read(search.future);

    verify(
      () => repository.saveBatch(params: params, request: batch),
    ).called(1);
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(2);
  });

  test('rejects an update matching an unchanged saved row', () async {
    await container.read(search.future);
    container.listen(drafts, (_, _) {});
    final unchanged = ValidityEntityFactory.makeRecord(
      code: product.code + 1,
      validityDate: brasiliaToday(),
    );
    final editor = container.read(drafts.notifier);
    editor.open([product, unchanged]);
    final rows = container.read(drafts)!.rows;
    editor.updateRow(
      rows.first.copyWith(
        date: rows.last.date,
        quantityText: rows.last.quantityText,
        notes: 'changed',
      ),
    );

    expect(await saveMixedDrafts(), isFalse);
    expect(
      parseErrorMessage(container.read(actions).error),
      defaultLocalizations.validityDuplicateRows,
    );
    expect(usage.lastUsageType, isNull);
    expect(container.read(drafts)!.rows.first.notes, 'changed');
    verify(
      () => repository.search(params: params, criteria: criteria),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });

  test(
    'a failed batch exposes its error and preserves drafts for retry',
    () async {
      await container.read(search.future);
      openMixedDrafts();
      when(
        () => repository.saveBatch(params: params, request: batch),
      ).thenAnswer((_) async => throw TimeoutException('response lost'));

      expect(await saveMixedDrafts(), isFalse);
      expect(container.read(actions).error, isA<TimeoutException>());
      expect(container.read(drafts)?.rows, hasLength(2));
      when(
        () => repository.saveBatch(params: params, request: batch),
      ).thenAnswer((_) async {});

      expect(await saveMixedDrafts(), isTrue);
      expect(container.read(actions).hasValue, isTrue);
      verify(
        () => repository.saveBatch(params: params, request: batch),
      ).called(2);
    },
  );

  test('removing the last saved row sends a delete-only batch', () async {
    await container.read(search.future);
    container.listen(drafts, (_, _) {});
    container.read(drafts.notifier)
      ..open(records)
      ..removeRow(0);
    final deletion = BSFValidityBatchSaveRequestEntity(
      enterpriseCode: product.enterpriseCode,
      productCode: product.productCode,
      productPackingCode: product.productPackingCode,
      deletedCodes: [product.code],
    );
    when(
      () => repository.saveBatch(params: params, request: deletion),
    ).thenAnswer((_) async {});

    expect(await saveMixedDrafts(), isTrue);
    verify(
      () => repository.saveBatch(params: params, request: deletion),
    ).called(1);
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
        verifyNever(() => repository.saveBatch(params: params, request: batch));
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
