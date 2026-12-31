import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/models/models.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'paginated_product_search_controller.g.dart';

@riverpod
class PaginatedProductSearchController
    extends _$PaginatedProductSearchController {
  CancelToken? _pending;

  @override
  ProductSearchState build(SearchProductKey key) {
    ref.cache(60);
    ref.watch(productSearchRequestParamsProvider().future);
    ref.onDispose(_reset);
    return ProductSearchState();
  }

  void _reset() {
    _pending?.cancel();
    _pending = null;
  }

  void clear() {
    _reset();
    state = ProductSearchState();
  }

  Future<void> search(ProductSearchParams criteria) async {
    if (state.criteria == criteria && state.isLoading) return;
    ref
        .read(appUsageStateControllerProvider.notifier)
        .addUsage(UsageType.searchProducts);
    if (state.criteria != criteria) {
      _reset();
      state = ProductSearchState(criteria: criteria);
    }
    await _load(1);
  }

  Future<void> nextPage() async {
    if (state.isLoading || !state.hasMore || state.error != null) return;
    await _load(state.lastPage + 1);
  }

  Future<void> refresh() async {
    if (state.criteria == null || state.loadingPage == 1) return;
    await _load(1);
  }

  Future<void> retry() async {
    final failed = state.failedPage;
    if (failed != null && !state.isLoading) await _load(failed);
  }

  Future<void> _load(int number) async {
    final criteria = state.criteria!;
    _pending?.cancel();
    final token = _pending = CancelToken('product search');
    state = ProductSearchState(
      criteria: criteria,
      page: state.page,
      loadingPage: number,
      detailsContext: number == 1 ? null : state.detailsContext,
    );
    try {
      final session = await ref.read(
        productSearchRequestParamsProvider().future,
      );
      if (token.isCancelled || !ref.mounted) return;
      final result = await ref
          .read(loadProductsRepositoryProvider)
          .search(
            params: session.forPage(number),
            searchParams: criteria,
            cancelToken: token,
          );
      if (token.isCancelled || !ref.mounted) return;

      // Refresh replaces all rows. Overlapping later pages keep the displayed row.
      final products = <String, ProductSummaryEntity>{
        if (number > 1)
          for (final row in state.products) row.rowKey: row,
      };
      for (final row in result.collection) {
        products.putIfAbsent(row.rowKey, () => row);
      }
      state = ProductSearchState(
        criteria: criteria,
        detailsContext: state.detailsContext,
        page: ProductPageEntity(
          actualPage: number,
          recordsByPage: result.recordsByPage,
          totalRecords:
              result.totalRecords ?? (number == 1 ? null : state.totalRecords),
          hasMore: result.hasMore,
          permissions: result.permissions,
          collection: List.unmodifiable(products.values),
        ),
      );
    } catch (error) {
      if (token.isCancelled || !ref.mounted) return;
      final denied = ProductSearchState.accessDenied(error);
      state = ProductSearchState(
        criteria: criteria,
        page: denied ? null : state.page,
        failedPage: denied ? 1 : number,
        error: error,
        detailsContext: denied ? null : state.detailsContext,
      );
    }
  }

  void updateProduct(ProductSummaryEntity product) {
    final page = state.page;
    if (page == null) return;
    final index = state.products.indexWhere(
      (row) => row.rowKey == product.rowKey,
    );
    if (index < 0) return;
    final old = state.products[index];
    if (old.identity != product.identity ||
        old.permissions != product.permissions ||
        old.eligibleDetails != product.eligibleDetails) {
      return;
    }
    final products = state.products.toList()..[index] = product;
    state = ProductSearchState(
      criteria: state.criteria,
      loadingPage: state.loadingPage,
      failedPage: state.failedPage,
      error: state.error,
      page: ProductPageEntity(
        actualPage: page.actualPage,
        recordsByPage: page.recordsByPage,
        hasMore: page.hasMore,
        totalRecords: page.totalRecords,
        permissions: page.permissions,
        collection: List.unmodifiable(products),
      ),
    );
  }
}
