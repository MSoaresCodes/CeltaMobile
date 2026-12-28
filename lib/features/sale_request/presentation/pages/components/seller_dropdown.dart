import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SellerDropdown extends ConsumerWidget {
  final int enterpriseCode;
  final void Function(EcSellerEntity seller) onChanged;
  final VoidCallback onRemove;
  final int? selectedSellerCode;
  const SellerDropdown({
    super.key,
    required this.enterpriseCode,
    required this.onChanged,
    required this.onRemove,
    required this.selectedSellerCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueWidget(
      value: ref.watch(sellersStateControllerProvider(enterpriseCode)),
      tryAgain: () =>
          ref.invalidate(sellersStateControllerProvider(enterpriseCode)),
      data: (sellers) {
        if (sellers.isEmpty) return const SizedBox.shrink();

        final selectedSeller = sellers
            .where((s) => s.Id == selectedSellerCode)
            .firstOrNull;
        sellers.sort((a, b) => a.Name.compareTo(b.Name));

        return Row(
          children: [
            Expanded(
              child: BaseDropDown<EcSellerEntity>(
                showLabelAtTopLeft: true,
                label: context.l10n.salesperson,
                selectedItem: selectedSeller,
                items: sellers.map((seller) {
                  return DropdownMenuItem(
                    value: seller,
                    child: Center(child: Text(seller.Name)),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
            if (selectedSeller != null) ...[
              gapW8,
              PrimaryIconButton(
                icon: const PlatformIcon(
                  materialIcon: Icons.close,
                  cupertinoIcon: CupertinoIcons.clear,
                  color: Colors.red,
                ),
                onPressed: onRemove,
                tooltip: context.l10n.removeSalesperson,
              ),
            ],
          ],
        );
      },
    );
  }
}
