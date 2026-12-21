import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeCovenantModel extends PaymentChangeCovenantEntity {
  PaymentChangeCovenantModel._({
    required super.id,
    required super.name,
    required List<PaymentChangeInstallmentLimitModel> installmentLimits,
  }) : super(installmentLimits: installmentLimits);

  factory PaymentChangeCovenantModel.fromJson(Map json) =>
      PaymentChangeCovenantModel._(
        id: json['id'] as int,
        name: json['name'] as String,
        installmentLimits: (json['installmentLimits'] as List)
            .map(
              (item) =>
                  PaymentChangeInstallmentLimitModel.fromJson(item as Map),
            )
            .toList(),
      );

  factory PaymentChangeCovenantModel.fromEntity(
    PaymentChangeCovenantEntity entity,
  ) => PaymentChangeCovenantModel._(
    id: entity.id,
    name: entity.name,
    installmentLimits: entity.installmentLimits
        .map(PaymentChangeInstallmentLimitModel.fromEntity)
        .toList(),
  );

  PaymentChangeCovenantEntity toEntity() => PaymentChangeCovenantEntity(
    id: id,
    name: name,
    installmentLimits: installmentLimits
        .map((item) => (item as PaymentChangeInstallmentLimitModel).toEntity())
        .toList(),
  );

  Map toJson() => {
    'id': id,
    'name': name,
    'installmentLimits': installmentLimits
        .map((item) => (item as PaymentChangeInstallmentLimitModel).toJson())
        .toList(),
  };
}
