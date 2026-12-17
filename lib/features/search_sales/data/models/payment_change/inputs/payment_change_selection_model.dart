import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeSelectionModel extends PaymentChangeSelectionEntity {
  const PaymentChangeSelectionModel.original({
    required super.enterpriseId,
    required super.movementId,
  }) : super.original();

  const PaymentChangeSelectionModel.customer({
    required super.enterpriseId,
    required super.movementId,
    required super.customerId,
    super.covenantId,
  }) : super.customer();

  factory PaymentChangeSelectionModel.fromJson(Map json) {
    final enterpriseId = json['enterpriseId'] as int;
    final movementId = json['movementId'] as int;
    final customerId = json['customerId'] as int?;
    final covenantId = json['covenantId'] as int?;

    if (customerId == null) {
      if (covenantId != null) {
        throw const FormatException('A covenant selection requires a customer');
      }
      return PaymentChangeSelectionModel.original(
        enterpriseId: enterpriseId,
        movementId: movementId,
      );
    }
    return PaymentChangeSelectionModel.customer(
      enterpriseId: enterpriseId,
      movementId: movementId,
      customerId: customerId,
      covenantId: covenantId,
    );
  }

  factory PaymentChangeSelectionModel.fromEntity(
    PaymentChangeSelectionEntity entity,
  ) {
    final customerId = entity.customerId;
    if (customerId == null) {
      return PaymentChangeSelectionModel.original(
        enterpriseId: entity.enterpriseId,
        movementId: entity.movementId,
      );
    }
    return PaymentChangeSelectionModel.customer(
      enterpriseId: entity.enterpriseId,
      movementId: entity.movementId,
      customerId: customerId,
      covenantId: entity.covenantId,
    );
  }

  PaymentChangeSelectionEntity toEntity() {
    final customerId = this.customerId;
    if (customerId == null) {
      return PaymentChangeSelectionEntity.original(
        enterpriseId: enterpriseId,
        movementId: movementId,
      );
    }
    return PaymentChangeSelectionEntity.customer(
      enterpriseId: enterpriseId,
      movementId: movementId,
      customerId: customerId,
      covenantId: covenantId,
    );
  }

  Map toJson() => {
    'enterpriseId': enterpriseId,
    'movementId': movementId,
    if (customerId != null) 'customerId': customerId,
    if (covenantId != null) 'covenantId': covenantId,
  };
}
