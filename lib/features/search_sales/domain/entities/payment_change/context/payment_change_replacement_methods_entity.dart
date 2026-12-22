import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeReplacementMethodsEntity extends Equatable {
  final PaymentChangeRepresentation representation;
  final List<PaymentChangeReplacementMethodEntity> atSightMethods;
  final List<PaymentChangeReplacementMethodEntity> manualMethods;

  PaymentChangeReplacementMethodsEntity({
    required this.representation,
    required List<PaymentChangeReplacementMethodEntity> atSightMethods,
    required List<PaymentChangeReplacementMethodEntity> manualMethods,
  }) : atSightMethods = List.unmodifiable(atSightMethods),
       manualMethods = List.unmodifiable(manualMethods);

  @override
  List<Object?> get props => [representation, atSightMethods, manualMethods];
}
