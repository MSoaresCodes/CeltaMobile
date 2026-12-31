import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/utils/extensions/extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_details_controller.g.dart';

@riverpod
class ProductDetailsController extends _$ProductDetailsController {
  CancelToken? _pending;

  @override
  AsyncValue<ProductDetailsEntity?> build(
    SearchProductKey key,
    String rowKey, {
    int? lastBuyEntranceQuantity,
  }) {
    // Bridge the interval between the Info tap and the first modal frame.
    ref.cache(2);
    ref.watch(
      paginatedProductSearchControllerProvider(
        key,
      ).select((s) => s.detailsContext),
    );
    ref.onDispose(_cancel);
    ref.onCancel(_cancel);
    return const AsyncData(null);
  }

  void _cancel() {
    _pending?.cancel();
    _pending = null;
  }

  void dismiss() {
    _cancel();
    state = const AsyncData(null);
  }

  /// Called only by the Info action, including explicit retry.
  Future<void> load() async {
    if (_pending != null) return;
    final list = paginatedProductSearchControllerProvider(key);
    final search = ref.read(list);
    final token = _pending = CancelToken('product details');
    state = const AsyncLoading();
    try {
      final row = search.products.where((p) => p.rowKey == rowKey).firstOrNull;
      if (row == null || search.criteria == null) {
        throw BsError.localized(CoreFailure.invalidState);
      }
      final request = ProductDetailsParams.fromSelection(
        search.criteria!,
        row,
        lastBuyEntranceQuantity: lastBuyEntranceQuantity,
      );
      final session = await ref.read(
        productSearchRequestParamsProvider().future,
      );
      if (token.isCancelled || !ref.mounted) return;
      final details = await ref
          .read(loadProductsRepositoryProvider)
          .loadDetails(
            params: session,
            detailsParams: request,
            cancelToken: token,
          );
      if (token.isCancelled || !ref.mounted) return;
      state = AsyncData(details);
    } catch (error, stack) {
      if (token.isCancelled || !ref.mounted) return;
      state = AsyncError(error, stack);
    } finally {
      if (identical(token, _pending)) _pending = null;
    }
  }
}
