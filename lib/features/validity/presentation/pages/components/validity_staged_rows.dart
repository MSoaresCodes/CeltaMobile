import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/features/validity/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

class ValidityStagedRows extends StatelessWidget {
  const ValidityStagedRows({
    super.key,
    required this.enterpriseCode,
    required this.rows,
  });

  final int enterpriseCode;
  final Iterable<ValidityStagedRow> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Center(child: BaseText(context.l10n.noResultsFound));
    }
    final groups = groupBy(rows, (row) {
      final product = row.product;
      final packing =
          product.PackingAbbreviation?.trim() ?? product.formattedPacking;
      return (
        product.ProductCode,
        packing,
        packing.isEmpty ? product.ProductPackingCode : null,
      );
    });
    return ListView(
      primary: false,
      children: [
        for (final group in groups.entries) ...[
          ValidityProductTile.staged(
            key: PageStorageKey((enterpriseCode, 'staged', group.key)),
            enterpriseCode: enterpriseCode,
            rows: group.value,
          ),
          gapH8,
        ],
      ],
    );
  }
}
