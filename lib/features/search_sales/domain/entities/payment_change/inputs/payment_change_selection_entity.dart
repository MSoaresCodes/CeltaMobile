import 'package:equatable/equatable.dart';

class PaymentChangeSelectionEntity extends Equatable {
  final int enterpriseId;
  final int movementId;
  final int? customerId;
  final int? covenantId;

  const PaymentChangeSelectionEntity.original({
    required this.enterpriseId,
    required this.movementId,
  }) : customerId = null,
       covenantId = null;

  const PaymentChangeSelectionEntity.customer({
    required this.enterpriseId,
    required this.movementId,
    required int this.customerId,
    this.covenantId,
  });

  @override
  List<Object?> get props => [enterpriseId, movementId, customerId, covenantId];
}
