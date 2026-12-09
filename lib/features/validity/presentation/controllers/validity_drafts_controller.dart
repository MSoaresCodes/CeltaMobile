import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'validity_drafts_controller.g.dart';

@riverpod
class ValidityDraftsController extends _$ValidityDraftsController {
  @override
  ValidityDraftState? build(
    int enterpriseCode,
    int productCode,
    int productPackingCode, [
    String? stagedGroup,
  ]) => null;

  void open(List<BSFValidityRecordEntity> records) {
    openDrafts(records.map(ValidityRowDraft.new));
  }

  void openDrafts(Iterable<ValidityRowDraft> drafts) {
    state = ValidityDraftState(rows: drafts);
  }

  void close() => state = null;

  void removeRow(int index) {
    final current = state!;
    final rows = [...current.rows];
    final code = rows.removeAt(index).original?.code;
    state = current.copyWith(
      rows: rows,
      deletedCodes: code == null ? null : {...current.deletedCodes, code},
    );
  }

  void addRow() {
    state = state!.copyWith(rows: [...state!.rows, ValidityRowDraft(null)]);
  }

  void removeAllRows() {
    final current = state!;
    state = current.copyWith(
      rows: [],
      deletedCodes: {
        ...current.deletedCodes,
        for (final row in current.rows)
          if (row.original case final record?) record.code,
      },
    );
  }

  void updateRow(ValidityRowDraft draft) {
    final current = state;
    if (current == null) return;
    final index = current.rows.indexWhere((e) => e.id == draft.id);
    if (index < 0) return;
    state = current.copyWith(rows: [...current.rows]..[index] = draft);
  }

  bool hasInvalidDates(DateTime today) =>
      state?.rows.any(
        (draft) => draft.isChanged && !draft.hasValidDate(today),
      ) ??
      false;

  void validateNoDuplicateRows() {
    final seen = <UniqueDraftIdentifier>{};
    for (final row in state?.rows ?? const <ValidityRowDraft>[]) {
      final key = row.uniqueDraftIdentifier;
      if (key != null && !seen.add(key)) {
        throw AppException.localized(CoreFailure.validityDuplicateRows);
      }
    }
  }
}
