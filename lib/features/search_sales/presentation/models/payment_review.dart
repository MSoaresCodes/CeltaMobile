import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/extensions/extensions.dart';
import 'package:flutter/foundation.dart' show mapEquals;

class PaymentReview {
  final PaymentChangeContextEntity context;
  final PaymentChangeDraftEntity draft;

  PaymentReview(this.context, this.draft);

  bool hasChangesFrom(PaymentChangeContextEntity original) {
    if (context.customer?.id != original.customer?.id ||
        context.covenantId != original.covenantId ||
        draft.discount != original.discount ||
        draft.surcharge != original.surcharge ||
        draft.groups.length != original.groups.length) {
      return true;
    }
    for (final group in draft.groups) {
      final before = original.groups
          .where((g) => g.representation == group.representation)
          .firstOrNull;
      if (before == null ||
          before.conditionId != group.conditionId ||
          before.portions.length != group.portions.length) {
        return true;
      }
      for (var i = 0; i < group.portions.length; i++) {
        if (before.portions[i].dueDate != group.portions[i].dueDate ||
            methodChanged(before, group, i)) {
          return true;
        }
      }
    }
    return false;
  }

  // Re-adding the same method can change its allocation ID or display order.
  static bool methodChanged(
    PaymentChangeGroupEntity before,
    PaymentChangeGroupEntity after,
    int index,
  ) {
    final installment = after.portions[index];
    final previous = installment.id > 0
        ? before.portions.where((row) => row.id == installment.id).firstOrNull
        : index < before.portions.length && before.portions[index].id == 0
        ? before.portions[index]
        : null;
    if (previous == null) return true;

    Map<int, int> totals(PaymentChangePortionEntity row, int? defaultMethodId) {
      final amounts = <int, int>{};
      for (final line in row.effectiveAllocations(defaultMethodId)) {
        amounts[line.methodId] =
            (amounts[line.methodId] ?? 0) + line.amountCents;
      }
      return amounts;
    }

    return !mapEquals(
      totals(previous, before.defaultMethodId),
      totals(installment, after.defaultMethodId),
    );
  }

  factory PaymentReview.original(PaymentChangeContextEntity original) =>
      PaymentReview(
        original,
        PaymentChangeDraftEntity(
          groups: original.groups,
          discount: original.discount,
          surcharge: original.surcharge,
        ),
      );

  late final methods = {
    for (final m in [
      ...context.defaultPaymentMethods,
      ...context.installmentPaymentMethods,
    ])
      m.id: m,
  };

  bool get hasInvalidMethods {
    final defaults = context.defaultPaymentMethods.map((m) => m.id).toSet();
    final installments = context.installmentPaymentMethods
        .map((m) => m.id)
        .toSet();
    for (final group in draft.groups) {
      if (group.defaultMethodId != null &&
          group.portions.any((e) => e.remainingCents > 0) &&
          !defaults.contains(group.defaultMethodId)) {
        return true;
      }
      for (final row in group.portions) {
        if (row.remainingCents > 0 && group.defaultMethodId == null) {
          return true;
        }
        if (row.allocations.any((a) => !installments.contains(a.methodId))) {
          return true;
        }
      }
    }
    return false;
  }

  late final int covenantCents = _calculateCovenantCents();

  int _calculateCovenantCents() {
    var total = 0;
    for (final group in draft.groups) {
      for (final row in group.portions) {
        for (final line in row.effectiveAllocations(group.defaultMethodId)) {
          if (methods[line.methodId]?.action == 'Covenant') {
            total += line.amountCents;
          }
        }
      }
    }
    return total;
  }
}
