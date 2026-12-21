import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:flutter/material.dart';

class PaymentSelector extends StatelessWidget {
  final String label;
  final int? selected;
  final Map<int, String> choices;
  final ValueChanged<int> onChanged;
  const PaymentSelector({
    super.key,
    required this.label,
    required this.selected,
    required this.choices,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Sizes.p12),
    child: BaseDropDown<int>(
      key: ValueKey(selected),
      label: label,
      showLabelAtTopLeft: true,
      selectedItem: choices.containsKey(selected) ? selected : null,
      items: [
        for (final entry in choices.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(
              entry.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    ),
  );
}
