import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/extensions/extensions.dart';

extension PaymentGroupTotals on PaymentChangeGroupEntity {
  bool canRemoveInstallment(PaymentChangePortionEntity row) =>
      portions.length > 1 &&
      row.changeCents == 0 &&
      row.financialCreditCents == 0;

  bool get hasSplitUsingDefault =>
      portions.length > 1 &&
      portions.any((p) => p.allocations.isNotEmpty && p.remainingCents > 0);

  bool allowsManualEdit(PaymentChangeGroupEntity next) {
    if (identical(this, next)) return true;
    final rows = next.portions;
    if (rows.length != portions.length ||
        next.baseDate != baseDate ||
        next.conditionId != conditionId ||
        next.composition != composition ||
        next.dueCents != dueCents) {
      return false;
    }
    for (final (index, row) in rows.indexed) {
      final previous = portions[index];
      if (row == previous) continue;
      if (row.id != previous.id ||
          row.dueDate != previous.dueDate ||
          row.amountCents != previous.amountCents ||
          row.changeCents != previous.changeCents ||
          row.financialCreditCents != previous.financialCreditCents ||
          row.allocations.any((a) => a.amountCents <= 0) ||
          row.allocatedCents > row.paymentTotalCents) {
        return false;
      }
    }
    return true;
  }

  int get paidCents => portions.fold<int>(0, (sum, row) {
    final paid = row.allocatedCents;
    return sum +
        (defaultMethodId != null && paid < row.amountCents
            ? row.amountCents
            : paid) -
        row.changeCents -
        row.financialCreditCents;
  });

  bool get amountMatches => portions.isNotEmpty && enteredCents == dueCents;

  bool get fullyPaid => amountMatches && paidCents == dueCents;

  int get enteredCents =>
      portions.fold<int>(0, (sum, item) => sum + item.amountCents);
}
