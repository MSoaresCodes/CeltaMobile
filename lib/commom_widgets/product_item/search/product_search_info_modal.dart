import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/presentation/extensions/extensions.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductSearchInfoModal extends ConsumerWidget {
  final ProductDetailsControllerProvider provider;
  final ProductSummaryEntity product;
  final SearchProductKey searchKey;
  final ProductSearchDisplayOptionsEntity? options;
  final int? historyCount;
  const ProductSearchInfoModal({
    super.key,
    required this.provider,
    required this.product,
    required this.searchKey,
    this.options,
    this.historyCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.l10n;
    final result = ref.watch(provider);
    if (result.isLoading) return const Center(child: LoadingWidget());
    if (result.hasError) {
      final denied = ProductSearchState.accessDenied(result.error!);
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Sizes.p16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BaseText.error(
                denied ? text.userLacksPermission : text.unexpectedError,
              ),
              gapH16,
              PrimaryButton(
                text: text.tryAgain,
                onPressed: () => ref.read(provider.notifier).load(),
              ),
            ],
          ),
        ),
      );
    }
    final details = result.value;
    if (details == null || details.identity != product.identity) {
      return Center(child: BaseText(text.noResultsFound));
    }
    return ProductDetailSections(
      details: details,
      hideWholesale: options?.hideWholesale == true,
      available: product.availableInfo(
        searchKey.routine,
        options: options,
        historyCount: historyCount,
        detailPermissions: details.permissions,
      ),
    );
  }
}
