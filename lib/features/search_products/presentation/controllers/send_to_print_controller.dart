import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/app_usage/app_usage.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/features/search_products/providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'send_to_print_controller.g.dart';

@riverpod
class SendToPrintController extends _$SendToPrintController {
  @override
  FutureOr<void> build(SearchProductKey searchKey, String rowKey) {
    ref.watch(productSearchRequestParamsProvider().future);
  }

  Future<void> send() async {
    if (state.isLoading) return;
    final list = paginatedProductSearchControllerProvider(searchKey);
    final product = ref
        .read(list)
        .products
        .where((row) => row.rowKey == rowKey)
        .firstOrNull;
    final marked = product?.pendantPrintLabel ?? false;
    if (product == null ||
        product.identity.enterpriseCode != searchKey.enterpriseCode) {
      return;
    }

    // A card can scroll out of the lazy list before its write completes.
    final requestRef = ref;
    final link = requestRef.keepAlive();
    state = const AsyncLoading();
    try {
      final session = await requestRef.read(
        productSearchRequestParamsProvider().future,
      );
      if (!requestRef.mounted) return;
      requestRef
          .read(appUsageStateControllerProvider.notifier)
          .addUsage(UsageType.sendToPrint);
      await requestRef
          .read(soapSendToPrintRepositoryProvider)
          .send(
            workingUrl: session.workingUrl,
            crossIdentity: session.crossIdentity!,
            enterpriseCode: product.identity.enterpriseCode,
            productPackingCode: product.identity.productPackingCode,
            newValue: !marked,
          );
      if (!requestRef.mounted) return;
      final current = requestRef
          .read(list)
          .products
          .where((row) => row.rowKey == rowKey)
          .firstOrNull;
      if (current != null && current.identity == product.identity) {
        requestRef
            .read(list.notifier)
            .updateProduct(current.copyWith(pendantPrintLabel: !marked));
      }
      state = const AsyncData(null);
    } catch (error, stack) {
      if (requestRef.mounted) state = AsyncError(error, stack);
    } finally {
      link.close();
    }
  }
}
