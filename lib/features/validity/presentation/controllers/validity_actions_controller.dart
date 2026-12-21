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
import 'package:celta_inventario/features/validity/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'validity_actions_controller.g.dart';

@riverpod
class ValidityActionsController extends _$ValidityActionsController {
  @override
  FutureOr<void> build(int enterpriseCode) {}

  Future<bool> insertAddProductsDrafts() async {
    if (state.isLoading) return false;
    final stagedRows = ref
        .read(validityAddProductsDraftsControllerProvider(enterpriseCode))
        .rows;
    if (stagedRows.isEmpty) return false;
    await _run((repository, params) async {
      final today = brasiliaToday();
      final inserts = <BSFValidityInsertRowEntity>[];
      for (final row in stagedRows) {
        final productCode = row.product.ProductCode;
        final packingCode = row.product.ProductPackingCode;
        final date = row.draft.date;
        final quantity = row.draft.quantity;
        if (productCode == null ||
            packingCode == null ||
            date == null ||
            quantity == null) {
          throw AppException.localized(CoreFailure.validityRowContainsError);
        }
        final insert = BSFValidityInsertRowEntity(
          productCode: productCode,
          productPackingCode: packingCode,
          validityDate: date,
          quantity: quantity,
          observations: row.draft.notes,
        );
        if (!insert.isValidFor(today)) {
          throw AppException.localized(CoreFailure.validityRowContainsError);
        }
        inserts.add(insert);
      }
      final request = BSFValidityInsertRequestEntity(
        enterpriseCode: enterpriseCode,
        rows: inserts,
      );
      await repository.insertProduct(params: params, request: request);
    });
    return ref.mounted && state is AsyncData<void>;
  }

  Future<void> updateRecords(List<BSFValidityUpdateRowEntity> rows) {
    final request = BSFValidityUpdateRequestEntity(
      enterpriseCode: enterpriseCode,
      rows: rows,
    );
    return _run((repository, params) async {
      await repository.update(params: params, request: request);
    });
  }

  Future<void> deleteRecord(int code) => _deleteRecords([code]);

  Future<bool> saveProductRows({
    required int productCode,
    required int productPackingCode,
  }) async {
    if (state.isLoading) return false;
    final draftsProvider = validityDraftsControllerProvider(
      enterpriseCode,
      productCode,
      productPackingCode,
    );
    final drafts = ref.read(draftsProvider);
    if (drafts == null) return false;

    final updates = <BSFValidityUpdateRowEntity>[];
    final inserts = <BSFValidityInsertRowEntity>[];
    final deletedCodes = drafts.deletedCodes.toList();
    final today = brasiliaToday();
    for (final draft in drafts.rows.where((draft) => draft.isChanged)) {
      final date = draft.date;
      final quantity = draft.quantity;
      if (date == null ||
          !draft.hasValidDate(today) ||
          quantity == null ||
          !quantity.isFinite ||
          quantity <= 0) {
        return false;
      }

      final original = draft.original;
      if (original == null) {
        inserts.add(
          BSFValidityInsertRowEntity(
            productCode: productCode,
            productPackingCode: productPackingCode,
            validityDate: date,
            quantity: quantity,
            observations: draft.notes,
          ),
        );
      } else {
        updates.add(
          BSFValidityUpdateRowEntity(
            code: original.code,
            validityDate: date,
            quantity: quantity,
            observations: draft.notes,
          ),
        );
      }
    }
    if (updates.isEmpty && inserts.isEmpty && deletedCodes.isEmpty) return true;

    final request = BSFValidityBatchSaveRequestEntity(
      enterpriseCode: enterpriseCode,
      productCode: productCode,
      productPackingCode: productPackingCode,
      inserts: inserts,
      updates: updates,
      deletedCodes: deletedCodes,
    );
    await _run((repository, params) async {
      await Future.wait([
        if (updates.isNotEmpty) _requirePermission(.validityUpdate),
        if (inserts.isNotEmpty) _requirePermission(.validityInsert),
        if (deletedCodes.isNotEmpty) _requirePermission(.validityDelete),
      ]);
      if (!ref.mounted) return;

      await repository.saveBatch(params: params, request: request);
    }, validate: ref.read(draftsProvider.notifier).validateNoDuplicateRows);
    return ref.mounted && state is AsyncData<void>;
  }

  Future<void> _requirePermission(BsResource resource) async {
    final allowed = await ref.read(
      canAccessResourceStateControllerProvider(.generic, resource).future,
    );
    if (!allowed) {
      throw AppException.localized(
        CoreFailure.yourUserDoesNotHavePermissionToPerformThisAction,
      );
    }
  }

  Future<void> deleteAllProductRecords(
    int productCode, {
    int? productPackingCode,
  }) async {
    final search = ref.read(validitySearchControllerProvider(enterpriseCode));
    if (search.isLoading || search.hasError) return;

    final codes = search.requireValue
        .where(
          (record) =>
              record.productCode == productCode &&
              (productPackingCode == null ||
                  record.productPackingCode == productPackingCode),
        )
        .map((record) => record.code)
        .toSet()
        .toList();
    if (codes.isEmpty) return;
    await _deleteRecords(codes);
  }

  Future<void> _deleteRecords(List<int> codes) => _run(
    (repository, params) => repository.deleteRecords(
      params: params,
      enterpriseCode: enterpriseCode,
      codes: codes,
    ),
    refreshOnError: true,
  );

  Future<void> deleteProduct(int productPackingCode) {
    final group = BSFValidityDeleteGroupEntity(
      enterpriseCode: enterpriseCode,
      productPackingCode: productPackingCode,
    );
    return _run((repository, params) {
      return repository.deleteProduct(params: params, group: group);
    });
  }

  Future<void> _run(
    Future<void> Function(IEcValidityRepository, EcRequestParams) action, {
    bool refreshOnError = false,
    void Function()? validate,
  }) async {
    if (state.isLoading) return;

    final keepAlive = ref.keepAlive();
    try {
      state = const AsyncLoading();
      final result = await AsyncValue.guard(() async {
        validate?.call();
        final repository = ref.read(ecValidityRepositoryProvider);
        final params = await ref.read(ecRequestParamsProvider().future);
        if (!ref.mounted) return;
        await action(repository, params);
      });

      if (!ref.mounted) return;
      if (result.hasValue) {
        unawaited(
          ref
              .read(appUsageStateControllerProvider.notifier)
              .addUsage(.manageValidity),
        );
      }
      if (result.hasValue || refreshOnError) {
        ref.invalidate(validitySearchControllerProvider(enterpriseCode));
      }
      state = result;
    } finally {
      keepAlive.close();
    }
  }
}
