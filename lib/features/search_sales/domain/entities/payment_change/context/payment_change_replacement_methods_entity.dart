import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeReplacementMethodsEntity extends Equatable {
  final PaymentChangeRepresentation representation;
  final List<int> atSightMethodIds;
  final List<int> manualMethodIds;

  PaymentChangeReplacementMethodsEntity({
    required this.representation,
    required List<int> atSightMethodIds,
    required List<int> manualMethodIds,
  }) : atSightMethodIds = List.unmodifiable(atSightMethodIds),
       manualMethodIds = List.unmodifiable(manualMethodIds);

  @override
  List<Object?> get props => [
    representation,
    atSightMethodIds,
    manualMethodIds,
  ];
}
