// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class AdjustPriceUIModel extends Equatable {
  final BSFPriceTableEntity? selectedTable;
  final List<BSFPriceTableEntity> editableTables;
  final PriceType? selectedPriceType;
  final bool? isSelectedClass;
  final bool? isSelectedGrid;
  final bool? isSelectedOperationalGrouping;
  final bool? isSelectedPackings;
  final DateTime? selectedStartDate;
  final DateTime? selectedEndDate;
  final Set<ReplicationTypes> selectedReplications;
  final List<ReplicationTypes> availableReplications;

  const AdjustPriceUIModel({
    this.selectedTable,
    this.editableTables = const [],
    this.selectedPriceType = PriceType.sale,
    this.isSelectedClass,
    this.isSelectedGrid,
    this.isSelectedOperationalGrouping,
    this.isSelectedPackings,
    this.selectedStartDate,
    this.selectedEndDate,
    this.selectedReplications = const <ReplicationTypes>{},
    this.availableReplications = const <ReplicationTypes>[],
  });

  @override
  List<Object?> get props => [
    selectedTable,
    editableTables,
    selectedPriceType,
    isSelectedClass,
    isSelectedGrid,
    isSelectedOperationalGrouping,
    isSelectedPackings,
    selectedStartDate,
    selectedEndDate,
    selectedReplications,
    availableReplications,
  ];

  bool get canSubmit {
    final table = selectedTable;
    return table != null &&
        table.code > 0 &&
        table.userCanChange &&
        (selectedPriceType == PriceType.sale ||
            (selectedPriceType == PriceType.offer && table.allowsOffer));
  }

  // Only the internal tables have suggested and minimum amounts.
  BSFInternalPriceType? get internalPriceType {
    final code = selectedTable?.code;
    return code == null ? null : BSFInternalPriceType.fromCode(code);
  }

  AdjustPriceUIModel copyWith({
    BSFPriceTableEntity? selectedTable,
    PriceType? selectedPriceType,
    bool? isSelectedClass,
    bool? isSelectedGrid,
    bool? isSelectedOperationalGrouping,
    bool? isSelectedPackings,
    DateTime? selectedStartDate,
    DateTime? selectedEndDate,
    Set<ReplicationTypes>? selectedReplications,
    List<ReplicationTypes>? availableReplications,
  }) {
    return AdjustPriceUIModel(
      selectedTable: selectedTable ?? this.selectedTable,
      editableTables: editableTables,
      selectedPriceType: selectedPriceType ?? this.selectedPriceType,
      isSelectedClass: isSelectedClass ?? this.isSelectedClass,
      isSelectedGrid: isSelectedGrid ?? this.isSelectedGrid,
      isSelectedOperationalGrouping:
          isSelectedOperationalGrouping ?? this.isSelectedOperationalGrouping,
      isSelectedPackings: isSelectedPackings ?? this.isSelectedPackings,
      selectedStartDate: selectedStartDate ?? this.selectedStartDate,
      selectedEndDate: selectedEndDate ?? this.selectedEndDate,
      selectedReplications: selectedReplications ?? this.selectedReplications,
      availableReplications:
          availableReplications ?? this.availableReplications,
    );
  }

  AdjustPriceUIModel annulValues({bool? annulEndDate}) {
    return AdjustPriceUIModel(
      selectedTable: selectedTable,
      editableTables: editableTables,
      selectedPriceType: this.selectedPriceType,
      isSelectedClass: this.isSelectedClass,
      isSelectedGrid: this.isSelectedGrid,
      isSelectedOperationalGrouping: this.isSelectedOperationalGrouping,
      isSelectedPackings: this.isSelectedPackings,
      selectedStartDate: this.selectedStartDate,
      selectedEndDate: annulEndDate == true ? null : this.selectedEndDate,
      selectedReplications: this.selectedReplications,
      availableReplications: this.availableReplications,
    );
  }
}
