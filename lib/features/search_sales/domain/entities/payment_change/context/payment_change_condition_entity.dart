import 'package:equatable/equatable.dart';

class PaymentChangeConditionEntity extends Equatable {
  final int id;
  final String description;
  final String composition;
  final bool internalReadSale;
  final bool isAtSight;

  const PaymentChangeConditionEntity({
    required this.id,
    required this.description,
    required this.composition,
    required this.internalReadSale,
    this.isAtSight = false,
  });

  @override
  List<Object?> get props => [
    id,
    description,
    composition,
    internalReadSale,
    isAtSight,
  ];
}
