import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'daily_sales_results_controller.g.dart';

@riverpod
class DailySalesResultsController extends _$DailySalesResultsController {
  @override
  Future<DailySalesResultsState> build(SaleMovementQuery query) async {
    final page = await ref.watch(dailySalesProvider(query).future);
    if (page.collection.isNotEmpty && page.actualPage != query.page) {
      throw AppException.localized(CoreFailure.salesPageMismatch);
    }
    return DailySalesResultsState(
      items: List.unmodifiable(page.collection),
      actualPage: page.actualPage,
      totalPages: page.totalPages,
    );
  }

  void updateSale(SaleMovementItemEntity sale) {
    final current = state.asData?.value;
    if (current == null ||
        sale.enterpriseId != query.enterpriseId ||
        (sale.id ?? 0) <= 0) {
      return;
    }
    final index = current.items.indexWhere(
      (e) => e.enterpriseId == sale.enterpriseId && e.id == sale.id,
    );
    if (index < 0) return;
    final items = current.items.toList()..[index] = sale;
    state = AsyncData(
      DailySalesResultsState(
        items: List.unmodifiable(items),
        actualPage: current.actualPage,
        totalPages: current.totalPages,
        isLoadingMore: current.isLoadingMore,
        loadMoreError: current.loadMoreError,
      ),
    );
  }

  Future<void> loadMore({bool retry = false}) async {
    final current = state.asData?.value;
    if (current == null ||
        current.isLoadingMore ||
        (current.loadMoreFailed && !retry) ||
        current.actualPage >= current.totalPages) {
      return;
    }

    final request = ref;
    final loading = current.withLoadStatus(isLoadingMore: true);
    state = AsyncData(loading);
    final nextPage = current.actualPage + 1;
    final provider = dailySalesProvider(
      SaleMovementQuery.daily(
        enterpriseId: query.enterpriseId,
        billingDay: query.billingDay,
        cancelled: query.cancelled,
        documentNumber: query.documentNumber,
        page: nextPage,
      ),
    );
    ref.invalidate(provider);
    final keepAlive = ref.keepAlive();
    final result = await AsyncValue.guard(() async {
      final page = await ref.read(provider.future);
      if (page.actualPage != nextPage) {
        throw AppException.localized(CoreFailure.salesPageMismatch);
      }
      return page;
    });
    keepAlive.close();
    if (!request.mounted) return;
    final latest = state.requireValue;
    state = AsyncData(switch (result) {
      AsyncData(:final value) => DailySalesResultsState(
        items: List.unmodifiable([...latest.items, ...value.collection]),
        actualPage: value.actualPage,
        totalPages: value.totalPages,
      ),
      AsyncError(:final error) => latest.withLoadStatus(loadMoreError: error),
      _ => latest,
    });
  }
}
