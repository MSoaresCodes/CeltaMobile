import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/features/adjust_cost/domain/entity/entity.dart';
import 'package:celta_inventario/features/adjust_cost/providers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'confirm_adjust_cost_controller.g.dart';

@riverpod
class ConfirmAdjustCostController extends _$ConfirmAdjustCostController {
  @override
  FutureOr<void> build(int enterpriseCode) {
    ref.cache(5);
  }

  Future<void> confirm(ProductSummaryEntity product, double newCost) async {
    if (state.isLoading ||
        !product.canAdjustCost ||
        product.identity.enterpriseCode != enterpriseCode) {
      return;
    }
    final key = SearchProductKey(
      enterpriseCode,
      BsRoutine.generic,
      Modules.adjustCost,
    );
    final provider = paginatedProductSearchControllerProvider(key);
    final list = ref.read(provider);
    if (!list.products.contains(product)) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final session = await ref.read(
        productSearchRequestParamsProvider().future,
      );
      if (!ref.mounted ||
          ref.read(provider).detailsContext != list.detailsContext) {
        return;
      }
      await ref
          .read(ecAdjustCostRepositoryProvider)
          .adjust(
            workingUrl: session.workingUrl,
            user: session.user,
            accessKey: session.accessKey,
            parameters: product.adjustmentFor(newCost),
          );
      if (!ref.mounted) return;
      ref
          .read(appUsageStateControllerProvider.notifier)
          .addUsage(UsageType.adjustCost);
      if (ref.read(provider).detailsContext != list.detailsContext) return;
      ref
          .read(provider.notifier)
          .updateProduct(product.copyWith(replacementCost: newCost));
    });
    if (ref.mounted) state = result;
  }
}
