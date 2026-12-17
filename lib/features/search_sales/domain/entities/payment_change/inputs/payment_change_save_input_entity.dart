import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeSaveInputEntity extends Equatable {
  final int enterpriseId;
  final int movementId;
  final int customerId;
  final int? covenantId;
  final String revision;
  final PaymentChangeDraftEntity draft;

  const PaymentChangeSaveInputEntity({
    required this.enterpriseId,
    required this.movementId,
    required this.customerId,
    this.covenantId,
    required this.revision,
    required this.draft,
  });

  @override
  List<Object?> get props => [
    enterpriseId,
    movementId,
    customerId,
    covenantId,
    revision,
    draft,
  ];
}
