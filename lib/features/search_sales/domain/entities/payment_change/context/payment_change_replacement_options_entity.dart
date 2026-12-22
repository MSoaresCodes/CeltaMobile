import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeReplacementOptionsEntity extends Equatable {
  final int? atSightConditionId;
  final int? manualConditionId;
  final PaymentChangeBlockReason? unavailableReason;
  final List<PaymentChangeReplacementMethodsEntity> groups;

  PaymentChangeReplacementOptionsEntity({
    this.atSightConditionId,
    this.manualConditionId,
    this.unavailableReason,
    List<PaymentChangeReplacementMethodsEntity> groups = const [],
  }) : groups = List.unmodifiable(groups);

  bool get hasVerifiedConditions {
    final atSight = atSightConditionId;
    final manual = manualConditionId;
    return unavailableReason == null &&
        atSight != null &&
        manual != null &&
        atSight > 0 &&
        manual > 0 &&
        atSight != manual;
  }

  @override
  List<Object?> get props => [
    atSightConditionId,
    manualConditionId,
    unavailableReason,
    groups,
  ];
}
