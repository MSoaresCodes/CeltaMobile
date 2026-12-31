import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/search_products/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductItem extends StatelessWidget {
  final ProductSummaryEntity product;
  final SearchProductKey searchKey;
  const ProductItem({
    super.key,
    required this.product,
    required this.searchKey,
  });

  @override
  Widget build(BuildContext context) {
    final marked = product.pendantPrintLabel ?? false;
    return ProductSummaryCard(
      product: product,
      searchKey: searchKey,
      bottom: Consumer(
        builder: (context, ref, _) {
          final provider = sendToPrintControllerProvider(
            searchKey,
            product.rowKey,
          );
          final status = ref.watch(provider);
          final color = marked ? context.theme.colorScheme.error : null;
          return Column(
            children: [
              PrimaryTextButton(
                text: marked
                    ? context.l10n.unmarkForPrinting
                    : context.l10n.markForPrinting,
                platformIcon: PlatformIcon(
                  cupertinoIcon: marked
                      ? CupertinoIcons.printer_fill
                      : CupertinoIcons.printer,
                  materialIcon: marked ? Icons.print_disabled : Icons.print,
                  color: status.isLoading ? context.theme.disabledColor : color,
                ),
                color: color,
                isLoading: status.isLoading,
                onPressed: status.isLoading
                    ? null
                    : () => ref.read(provider.notifier).send(),
              ),
              if (status.error case final error?)
                Padding(
                  padding: const EdgeInsets.all(Sizes.p8),
                  child: BaseText.error(
                    context.l10n.printingUpdateFailed(
                      parseErrorMessage(error, translations: context.l10n),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
