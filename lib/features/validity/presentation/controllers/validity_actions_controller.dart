import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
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

  Future<void> insertProduct(List<BSFValidityInsertRowEntity> rows) {
    final request = BSFValidityInsertRequestEntity(
      enterpriseCode: enterpriseCode,
      rows: rows,
    );
    return _run((repository, params) async {
      await repository.insertProduct(params: params, request: request);
    });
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
    Future<void> Function(IEcValidityRepository, EcRequestParams) action,
  ) async {
    if (state.isLoading) return;

    final keepAlive = ref.keepAlive();
    try {
      state = const AsyncLoading();
      final result = await AsyncValue.guard(() async {
        final repository = ref.read(ecValidityRepositoryProvider);
        final params = await ref.read(ecRequestParamsProvider().future);
        if (!ref.mounted) return;
        await action(repository, params);
      });

      if (!ref.mounted) return;
      if (result.hasValue) {
        ref.invalidate(validitySearchControllerProvider(enterpriseCode));
      }
      state = result;
    } finally {
      keepAlive.close();
    }
  }
}
