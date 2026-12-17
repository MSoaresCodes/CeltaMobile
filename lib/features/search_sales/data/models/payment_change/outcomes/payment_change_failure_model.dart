import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeFailureModel extends PaymentChangeFailureEntity {
  const PaymentChangeFailureModel({required super.code, super.reason});

  factory PaymentChangeFailureModel.fromJson(Map json) {
    final reason = json['reason'];
    return PaymentChangeFailureModel(
      code: PaymentChangeFailureCode.fromWireValue(json['code']),
      reason: reason == null
          ? null
          : PaymentChangeBlockReason.fromWireValue(reason as String),
    );
  }

  factory PaymentChangeFailureModel.fromEntity(
    PaymentChangeFailureEntity entity,
  ) => PaymentChangeFailureModel(code: entity.code, reason: entity.reason);

  PaymentChangeFailureEntity toEntity() =>
      PaymentChangeFailureEntity(code: code, reason: reason);

  Map toJson() => {
    'code': code.wireValue,
    if (reason != null) 'reason': reason!.wireValue,
  };
}
