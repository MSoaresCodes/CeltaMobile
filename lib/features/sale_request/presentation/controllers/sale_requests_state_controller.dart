import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/providers/ec_request_params/ec_request_params.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/sale_request/providers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sale_requests_state_controller.g.dart';

@riverpod
class SaleRequestsStateController extends _$SaleRequestsStateController {
  ({
    DateTime startDate,
    DateTime? endDate,
    List<String>? personalizedCodes,
    int? sellerCode,
    int? recordsByPage,
  })? _lastSearch;

  @override
  FutureOr<EcPaginationResults<SaleRequestEntity>?> build(
    int enterpriseCode,
  ) async {
    ref.cache();
    return null;
  }

  Future<void> load({
    required DateTime startDateHourOfCreation,
    DateTime? endDateHourOfCreation,
    List<String>? personalizedCodes,
    int? sellerCode,
    int? actualPage,
    int? recordsByPage,
  }) async {
    _lastSearch = (
      startDate: startDateHourOfCreation,
      endDate: endDateHourOfCreation,
      personalizedCodes: personalizedCodes,
      sellerCode: sellerCode,
      recordsByPage: recordsByPage,
    );
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final params = await ref.read(
        ecRequestParamsProvider(
          actualPage: actualPage,
          recordsByPage: recordsByPage,
        ).future,
      );

      ref
          .read(appUsageStateControllerProvider.notifier)
          .addUsage(UsageType.shallowSearchSaleRequest);

      ref.invalidate(saleRequestDetailsStateControllerProvider);

      return await ref
          .read(ecSaleRequestsRepositoryProvider)
          .get(
            params: params,
            enterpriseIds: [enterpriseCode],
            endDateHourOfCreation: endDateHourOfCreation,
            startDateHourOfCreation: startDateHourOfCreation,
            personalizedCodes: personalizedCodes,
            sellerCode: sellerCode,
            mountCustomer: true,
            mountSeller: true,
            mountRequestType: true,
          );
    });
  }

  Future<void> changePage(int page) async {
    final search = _lastSearch;
    if (search == null) return;

    await load(
      startDateHourOfCreation: search.startDate,
      endDateHourOfCreation: search.endDate,
      personalizedCodes: search.personalizedCodes,
      sellerCode: search.sellerCode,
      recordsByPage: search.recordsByPage,
      actualPage: page,
    );
  }

  void updateSingleRequestInList(SaleRequestEntity updatedRequest) {
    if (state is! AsyncData) return;

    final currentData = state.value;
    if (currentData == null) return;

    final updatedCollection = currentData.collection.toList();

    updatedCollection.removeWhere((item) => item.Id == updatedRequest.Id);
    updatedCollection.insert(0, updatedRequest);

    state = AsyncData(
      EcPaginationResults<SaleRequestEntity>(
        collection: updatedCollection,
        totalRecords: currentData.totalRecords,
        totalPages: currentData.totalPages,
        recordsOnThisPage: currentData.recordsOnThisPage,
        recordsByPage: currentData.recordsByPage,
        actualPage: currentData.actualPage,
      ),
    );
  }
}
