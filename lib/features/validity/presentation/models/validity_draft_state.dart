import 'package:celta_inventario/features/validity/presentation/models/models.dart';

class ValidityDraftState {
  ValidityDraftState({
    required Iterable<ValidityRowDraft> rows,
    Set<int> deletedCodes = const <int>{},
  }) : rows = List.unmodifiable(rows),
       deletedCodes = Set.unmodifiable(deletedCodes);

  final List<ValidityRowDraft> rows;
  final Set<int> deletedCodes;

  ValidityDraftState copyWith({
    Iterable<ValidityRowDraft>? rows,
    Set<int>? deletedCodes,
  }) => ValidityDraftState(
    rows: rows ?? this.rows,
    deletedCodes: deletedCodes ?? this.deletedCodes,
  );
}
