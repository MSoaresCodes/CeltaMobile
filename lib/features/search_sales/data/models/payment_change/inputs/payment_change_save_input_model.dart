import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeSaveInputModel extends PaymentChangeSaveInputEntity {
  const PaymentChangeSaveInputModel({
    required super.enterpriseId,
    required super.movementId,
    required super.customerId,
    super.covenantId,
    required super.revision,
    required PaymentChangeDraftModel super.draft,
  });

  factory PaymentChangeSaveInputModel.fromJson(Map json) =>
      PaymentChangeSaveInputModel(
        enterpriseId: json['enterpriseId'] as int,
        movementId: json['movementId'] as int,
        customerId: json['customerId'] as int,
        covenantId: json['covenantId'] as int?,
        revision: json['revision'] as String,
        draft: PaymentChangeDraftModel.fromJson(json['draft'] as Map),
      );

  factory PaymentChangeSaveInputModel.fromEntity(
    PaymentChangeSaveInputEntity entity,
  ) => PaymentChangeSaveInputModel(
    enterpriseId: entity.enterpriseId,
    movementId: entity.movementId,
    customerId: entity.customerId,
    covenantId: entity.covenantId,
    revision: entity.revision,
    draft: PaymentChangeDraftModel.fromEntity(entity.draft),
  );

  PaymentChangeSaveInputEntity toEntity() => PaymentChangeSaveInputEntity(
    enterpriseId: enterpriseId,
    movementId: movementId,
    customerId: customerId,
    covenantId: covenantId,
    revision: revision,
    draft: (draft as PaymentChangeDraftModel).toEntity(),
  );

  Map toJson() => {
    'enterpriseId': enterpriseId,
    'movementId': movementId,
    'customerId': customerId,
    'covenantId': ?covenantId,
    'revision': revision,
    'draft': (draft as PaymentChangeDraftModel).toJson(),
  };
}
