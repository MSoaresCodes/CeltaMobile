import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';

class ValidityRowDraft {
  ValidityRowDraft(this.original)
    : date = original?.validityDate,
      quantityText = original?.quantity.toString().toBrl() ?? '',
      notes = original?.observations ?? '';

  final BSFValidityRecordEntity? original;
  DateTime? date;
  String quantityText;
  String notes;

  double? get quantity => quantityText.toDouble();

  bool get hasValidQuantity {
    return quantity != null && quantity!.isFinite && quantity! > 0;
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
