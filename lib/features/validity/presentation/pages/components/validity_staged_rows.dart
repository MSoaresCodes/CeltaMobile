import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/commom_widgets/product_item/properties/properties.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ValidityStagedRows extends StatelessWidget {
  const ValidityStagedRows({
    super.key,
    required this.rows,
    required this.onEdit,
    required this.onRemove,
  });

  final Iterable<ValidityStagedRow> rows;
  final ValueChanged<ValidityStagedRow> onEdit;
  final ValueChanged<ValidityStagedRow> onRemove;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Center(child: BaseText(context.l10n.noResultsFound));
    }
    final groups = <int?, Map<int?, List<ValidityStagedRow>>>{};
    for (final row in rows) {
      groups
          .putIfAbsent(row.product.ProductCode, () => {})
          .putIfAbsent(row.product.ProductPackingCode, () => [])
          .add(row);
    }

    return ListView(
      primary: false,
      children: [
        for (final group in groups.values) ...[
          BaseText.title(group.values.first.first.product.Name ?? ''),
          for (final packing in group.values) ...[
            Padding(
              padding: const EdgeInsets.only(left: Sizes.p8, top: Sizes.p4),
              child: BaseText.titleMedium(
                NameAndPacking(product: packing.first.product).subtitle.trim(),
              ),
            ),
            for (final row in packing)
              ListTile(
                key: ValueKey(row.draft.id),
                title: BaseText(
                  [
                    row.draft.date!.formatDate(),
                    row.draft.quantityText,
                  ].where((text) => text.isNotEmpty).join(' · '),
                ),
                subtitle: row.draft.notes.trim().isEmpty
                    ? null
                    : BaseText(row.draft.notes),
                onTap: () => onEdit(row),
                trailing: IconButton(
                  tooltip: context.l10n.remove,
                  icon: const PlatformIcon(
                    materialIcon: Icons.delete_outline,
                    cupertinoIcon: CupertinoIcons.delete,
                  ),
                  onPressed: () => onRemove(row),
                ),
              ),
          ],
        ],
      ],
    );
  }
}
