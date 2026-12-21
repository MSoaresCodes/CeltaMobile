import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';

String paymentConditionLabel(
  PaymentChangeGroupEntity group,
  PaymentChangeConditionEntity? condition,
) {
  if (condition?.internalReadSale == true && group.portions.isNotEmpty) {
    final dueDates = group.portions.map((p) => p.dueDate.formatDate());
    final amounts = group.portions.map(
      (p) => p.amountCents.formatHundredths().replaceAll('.', ','),
    );
    return '[${dueDates.join(';')}],[${amounts.join(';')}]';
  }
  final composition = group.composition?.trim();
  if (composition != null && composition.isNotEmpty && composition != '0') {
    return composition;
  }
  return condition?.description ?? group.conditionId.toString();
}
