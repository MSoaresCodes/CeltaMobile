import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'validity_drafts_controller.g.dart';

@riverpod
class ValidityDraftsController extends _$ValidityDraftsController {
  @override
  List<ValidityRowDraft>? build(
    int enterpriseCode,
    int productCode,
    int productPackingCode,
  ) => null;

  void open(List<BSFValidityRecordEntity> records) {
    state = List.unmodifiable(records.map(ValidityRowDraft.new));
  }

  void close() => state = null;

  void addRow() {
    state = List.unmodifiable([...state!, ValidityRowDraft(null)]);
  }

  void updateRow(int index, ValidityRowDraft draft) {
    state = List.unmodifiable([...state!]..[index] = draft);
  }

  bool hasInvalidDates(DateTime today) =>
      state?.any((draft) => draft.isChanged && !draft.hasValidDate(today)) ??
      false;
}
