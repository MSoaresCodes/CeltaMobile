import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeGenerationInputEntity extends Equatable {
  final PaymentChangeSelectionEntity selection;
  final String revision;
  final PaymentChangeRepresentation representation;
  final DateTime baseDate;
  final int conditionId;
  final PaymentChangeAdjustmentEntity? discount;
  final PaymentChangeAdjustmentEntity? surcharge;

  PaymentChangeGenerationInputEntity({
    required this.selection,
    required this.revision,
    required this.representation,
    required DateTime baseDate,
    required this.conditionId,
    this.discount,
    this.surcharge,
  }) : baseDate = DateTime.utc(baseDate.year, baseDate.month, baseDate.day);

  @override
  List<Object?> get props => [
    selection,
    revision,
    representation,
    baseDate,
    conditionId,
    discount,
    surcharge,
  ];
}
