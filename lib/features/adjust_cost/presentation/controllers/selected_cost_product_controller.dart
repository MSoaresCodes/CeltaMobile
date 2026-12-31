import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selected_cost_product_controller.g.dart';

@riverpod
class SelectedCostProductController extends _$SelectedCostProductController {
  @override
  String? build(SearchProductKey key) {
    // Appending a page keeps the selection. A new search or refresh clears it.
    ref.watch(
      paginatedProductSearchControllerProvider(
        key,
      ).select((s) => s.detailsContext),
    );
    return null;
  }

  void toggle(String rowKey) {
    state = state == rowKey ? null : rowKey;
  }
}
