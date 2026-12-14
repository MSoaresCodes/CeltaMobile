import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class DailySalesResultsState {
  final List<SaleMovementItemEntity> items;
  final int actualPage;
  final int totalPages;
  final bool isLoadingMore;
  final Object? loadMoreError;
  bool get loadMoreFailed => loadMoreError != null;

  const DailySalesResultsState({
    required this.items,
    required this.actualPage,
    required this.totalPages,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  DailySalesResultsState withLoadStatus({
    bool isLoadingMore = false,
    Object? loadMoreError,
  }) => DailySalesResultsState(
    items: items,
    actualPage: actualPage,
    totalPages: totalPages,
    isLoadingMore: isLoadingMore,
    loadMoreError: loadMoreError,
  );
}
