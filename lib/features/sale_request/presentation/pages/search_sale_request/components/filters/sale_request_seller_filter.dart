import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/sale_request/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SaleRequestSellerFilter extends ConsumerWidget {
  const SaleRequestSellerFilter({
    super.key,
    required this.enterpriseCode,
    required this.sellerCode,
    required this.onChanged,
  });

  final int enterpriseCode;
  final int? sellerCode;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = sellersStateControllerProvider(enterpriseCode);
    return AsyncValueWidget(
      value: ref.watch(provider),
      tryAgain: () => ref.invalidate(provider),
      useLinearProgressIndicator: true,
      data: (sellers) {
        if (sellers.isEmpty) return const SizedBox.shrink();

        final sortedSellers = [...sellers]
          ..sort((a, b) => a.Name.compareTo(b.Name));

        return Row(
          children: [
            Expanded(
              child: BaseDropDown<int>(
                showLabelAtTopLeft: true,
                label: context.l10n.salesperson,
                selectedItem: sellers.any((seller) => seller.Id == sellerCode)
                    ? sellerCode
                    : null,
                items: sortedSellers
                    .map(
                      (seller) => DropdownMenuItem(
                        value: seller.Id,
                        child: Text(
                          seller.Name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
            if (sellerCode != null) ...[
              gapW8,
              PrimaryIconButton(
                icon: const Icon(Icons.clear),
                tooltip: context.l10n.removeSalesperson,
                onPressed: () => onChanged(null),
              ),
            ],
          ],
        );
      },
    );
  }
}
