import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductDetailPurchases extends StatelessWidget {
  final int enterprise;
  final List<ProductPurchaseEntity> purchases;
  const ProductDetailPurchases({
    super.key,
    required this.enterprise,
    required this.purchases,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final buy in purchases)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Sizes.p8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TitleAndSubTitle(
                    title: l10n.supplier,
                    subTitle: buy.supplier,
                  ),
                  TitleAndSubTitle(title: l10n.number, subTitle: buy.number),
                  TitleAndSubTitle(
                    title: l10n.date,
                    subTitle: buy.entranceDate.formatDate(
                      DateFormatType.ddMMyyyyHHmm,
                    ),
                  ),
                  TitleAndSubTitle(title: l10n.cfop, subTitle: buy.fiscalCode),
                  TitleAndSubTitle(
                    title: l10n.packaging,
                    subTitle: buy.packing,
                  ),
                  TitleAndSubTitle(
                    title: l10n.quantity,
                    subTitle: buy.quantity,
                  ),
                  Consumer(
                    builder: (context, ref, _) => PrimaryTextButton(
                      text: l10n.purchaseDetails,
                      onPressed: () => ref
                          .read(tryAccessModuleControllerProvider.notifier)
                          .tryAccess(
                            context: context,
                            route: Routes.buyMovementDetails,
                            enterpriseCode: enterprise,
                            module: Modules.buyMovement,
                            pathParameters: {
                              'buyMovementCode': buy.code.toString(),
                              'enterpriseCode': enterprise.toString(),
                            },
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
