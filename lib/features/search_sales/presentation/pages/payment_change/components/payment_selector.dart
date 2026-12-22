import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter/material.dart';

class PaymentSelector extends StatelessWidget {
  final String label;
  final int? selected;
  final List<PaymentChangeReplacementMethodEntity> methods;
  final ValueChanged<int> onChanged;
  const PaymentSelector({
    super.key,
    required this.label,
    required this.selected,
    required this.methods,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Sizes.p12),
    child: BaseDropDown<int>(
      key: ValueKey(selected),
      label: label,
      showLabelAtTopLeft: true,
      selectedItem: selected,
      items: [
        for (final method in methods)
          DropdownMenuItem(
            value: method.id,
            child: Text(
              method.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    ),
  );
}
