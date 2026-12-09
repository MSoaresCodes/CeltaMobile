import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';

typedef UniqueDraftIdentifier = (int year, int month, int day, double quantity);
typedef UniqueRowIdentifier = (
  int? productCode,
  int? productPackingCode,
  UniqueDraftIdentifier uniqueDraftIdentifier,
);

class ValidityRowDraft {
  ValidityRowDraft(this.original)
    : id = Object(),
      date = original?.validityDate,
      quantityText = original?.quantity.toString().toBrl(3, true) ?? '',
      notes = original?.observations ?? '';

  ValidityRowDraft._(
    this.id,
    this.original,
    this.date,
    this.quantityText,
    this.notes,
  );

  final Object id;
  final BSFValidityRecordEntity? original;
  final DateTime? date;
  final String quantityText;
  final String notes;

  ValidityRowDraft copyWith({
    DateTime? date,
    String? quantityText,
    String? notes,
  }) => ValidityRowDraft._(
    id,
    original,
    date ?? this.date,
    quantityText ?? this.quantityText,
    notes ?? this.notes,
  );

  double? get quantity => quantityText.toDouble();

  UniqueDraftIdentifier? get uniqueDraftIdentifier {
    final day = date;
    final amount = quantity;
    if (day == null || amount == null || !amount.isFinite) return null;
    return (day.year, day.month, day.day, amount);
  }

  bool isValidFor(DateTime today) {
    final amount = quantity;
    return hasValidDate(today) &&
        amount != null &&
        amount.isFinite &&
        amount > 0;
  }

  bool hasValidDate(DateTime today) {
    return date != null &&
        !DateTime(date!.year, date!.month, date!.day).isBefore(today);
  }

  bool get isChanged =>
      original == null ||
      date != original!.validityDate ||
      quantity != original!.quantity ||
      notes != (original!.observations ?? '');
}
