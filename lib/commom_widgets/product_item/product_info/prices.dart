import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/core/providers/resource/resource.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Prices extends ConsumerWidget {
  const Prices({super.key, required this.widget});
  final ProductInfoModal widget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final original = widget.product;
    final enterpriseCode = original.EnterpriseCode;
    final plu = original.PLU;
    final product = enterpriseCode != null && plu != null
        ? ref.watch(
                selectedProductStateControllerProvider(
                  enterpriseCode,
                  plu,
                ).select((state) => state.value),
              ) ??
              original
        : original;
    final priceTables = product.priceTypes;

    return ResponsiveScrollableWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: BaseText.headline(context.l10n.prices)),
              gapW12,
              PrimaryIconButton(
                onPressed: () {
                  ref
                      .read(tryAccessModuleControllerProvider.notifier)
                      .tryAccess(
                        context: context,
                        module: Modules.adjustPrice,
                        route: Routes.adjustSalePrice,
                        enterpriseCode: widget.product.EnterpriseCode,
                        extra: product,
                        pathParameters: {
                          'enterpriseCode': widget.product.EnterpriseCode
                              .toString(),
                          'plu': widget.product.PLU!,
                        },
                      );
                },
                icon: const PlatformIcon(
                  cupertinoIcon: CupertinoIcons.pencil,
                  materialIcon: Icons.edit,
                ),
              ),
            ],
          ),
          Consumer(
            builder: (context, ref, child) {
              final hasError = ref.watch(
                canAccessResourceStateControllerProvider(
                  BsRoutine.adjustSalePrice,
                  BsResource.adjustSalePrice,
                ).select((s) => s.hasError),
              );

              final isLoading = ref.watch(
                canAccessResourceStateControllerProvider(
                  BsRoutine.adjustSalePrice,
                  BsResource.adjustSalePrice,
                ).select((s) => s.isLoading),
              );

              if (hasError) {
                return Padding(
                  padding: const EdgeInsets.all(Sizes.p8),
                  child: PrimaryButton(
                    text: context.l10n.refreshPermissionToEndOffers,
                    isLoading: isLoading,
                    onPressed: () =>
                        ref.invalidate(soapResourceDatasourceProvider),
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
          gapH8,
          if (priceTables == null)
            for (final saleType in BSFInternalPriceType.values)
              PracticedPrice.legacy(saleType: saleType, product: product)
          else if (priceTables.isEmpty)
            BaseText(context.l10n.noCurrentPrice)
          else
            for (final table in priceTables)
              PracticedPrice.table(table: table, product: product),
        ],
      ),
    );
  }
}
