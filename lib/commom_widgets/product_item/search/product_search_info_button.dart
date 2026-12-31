import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/presentation/extensions/extensions.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductSearchInfoButton extends ConsumerWidget {
  final ProductSummaryEntity product;
  final SearchProductKey searchKey;
  final ProductSearchDisplayOptionsEntity? options;
  final int? lastBuyEntranceQuantity;
  const ProductSearchInfoButton({
    super.key,
    required this.product,
    required this.searchKey,
    this.options,
    this.lastBuyEntranceQuantity,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableSections = product.availableInfo(
      searchKey.routine,
      options: options,
      historyCount: lastBuyEntranceQuantity,
    );
    if (!availableSections.hasAny) return const SizedBox.shrink();
    return PrimaryTextButton(
      text: context.l10n.info,
      platformIcon: PlatformIcon(
        cupertinoIcon: CupertinoIcons.info_circle_fill,
        materialIcon: Icons.info,
        color: context.theme.primaryColor,
        size: Sizes.p20,
      ),
      onPressed: () {
        if (ModalRoute.isCurrentOf(context) == false) return;
        FocusManager.instance.primaryFocus?.unfocus();
        final provider = productDetailsControllerProvider(
          searchKey,
          product.rowKey,
          lastBuyEntranceQuantity: lastBuyEntranceQuantity,
        );
        ref.read(provider.notifier).load();
        showModalPage<void>(
          ProductSearchInfoModal(
            provider: provider,
            product: product,
            searchKey: searchKey,
            options: options,
            historyCount: lastBuyEntranceQuantity,
          ),
          context,
        );
      },
    );
  }
}
