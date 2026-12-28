import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeReplacementOptionsEntity extends Equatable {
  final int? atSightConditionId;
  final int? manualConditionId;
  final PaymentChangeBlockReason? unavailableReason;
  final List<PaymentChangeReplacementMethodsEntity> groups;
  final List<PaymentChangeReplacementMethodEntity> restrictedMethods;
  final String? restrictionDescription;

  PaymentChangeReplacementOptionsEntity({
    this.atSightConditionId,
    this.manualConditionId,
    this.unavailableReason,
    List<PaymentChangeReplacementMethodsEntity> groups = const [],
    List<PaymentChangeReplacementMethodEntity> restrictedMethods = const [],
    this.restrictionDescription,
  }) : groups = List.unmodifiable(groups),
       restrictedMethods = List.unmodifiable(restrictedMethods);

  @override
  List<Object?> get props => [
    atSightConditionId,
    manualConditionId,
    unavailableReason,
    groups,
    restrictedMethods,
    restrictionDescription,
  ];
}
