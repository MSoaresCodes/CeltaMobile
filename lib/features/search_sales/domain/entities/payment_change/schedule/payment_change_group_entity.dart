import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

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

enum PaymentChangeRepresentation {
  fiscal('fiscal'),
  nonFiscal('nonFiscal');

  const PaymentChangeRepresentation(this.wireValue);

  final String wireValue;

  static PaymentChangeRepresentation fromWireValue(Object? value) {
    for (final representation in values) {
      if (representation.wireValue == value) return representation;
    }
    throw const FormatException('Invalid payment representation');
  }
}
