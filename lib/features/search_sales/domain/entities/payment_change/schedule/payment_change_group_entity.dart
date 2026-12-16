import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

enum PaymentChangeRepresentation { fiscal, nonFiscal }

class PaymentChangeGroupEntity extends Equatable {
  final PaymentChangeRepresentation representation;
  final DateTime baseDate;
  final int dueCents;
  final int conditionId;
  final String? composition;
  final int? defaultMethodId;
  final List<PaymentChangePortionEntity> portions;

  PaymentChangeGroupEntity({
    required this.representation,
    required DateTime baseDate,
    required this.dueCents,
    required this.conditionId,
    required this.composition,
    required this.defaultMethodId,
    required List<PaymentChangePortionEntity> portions,
  }) : baseDate = DateTime.utc(baseDate.year, baseDate.month, baseDate.day),
       portions = List.unmodifiable(portions);

  @override
  List<Object?> get props => [
    representation,
    baseDate,
    dueCents,
    conditionId,
    composition,
    defaultMethodId,
    portions,
  ];
}
