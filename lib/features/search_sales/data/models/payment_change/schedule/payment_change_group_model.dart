import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeGroupModel extends PaymentChangeGroupEntity {
  PaymentChangeGroupModel._({
    required super.representation,
    required super.baseDate,
    required super.dueCents,
    required super.conditionId,
    required super.composition,
    required super.defaultMethodId,
    required List<PaymentChangePortionModel> portions,
  }) : super(portions: portions);

  factory PaymentChangeGroupModel.fromJson(Map json) =>
      PaymentChangeGroupModel._(
        representation: PaymentChangeRepresentation.fromWireValue(
          json['representation'],
        ),
        baseDate: decodePaymentChangeDate(json['baseDate']),
        dueCents: json['dueCents'] as int,
        conditionId: json['conditionId'] as int,
        composition: json['composition'] as String?,
        defaultMethodId: json['defaultMethodId'] as int?,
        portions: (json['portions'] as List)
            .map((item) => PaymentChangePortionModel.fromJson(item as Map))
            .toList(),
      );

  factory PaymentChangeGroupModel.fromEntity(PaymentChangeGroupEntity entity) =>
      PaymentChangeGroupModel._(
        representation: entity.representation,
        baseDate: entity.baseDate,
        dueCents: entity.dueCents,
        conditionId: entity.conditionId,
        composition: entity.composition,
        defaultMethodId: entity.defaultMethodId,
        portions: entity.portions
            .map(PaymentChangePortionModel.fromEntity)
            .toList(),
      );

  PaymentChangeGroupEntity toEntity() => PaymentChangeGroupEntity(
    representation: representation,
    baseDate: baseDate,
    dueCents: dueCents,
    conditionId: conditionId,
    composition: composition,
    defaultMethodId: defaultMethodId,
    portions: portions
        .map((item) => (item as PaymentChangePortionModel).toEntity())
        .toList(),
  );

  Map toJson() => {
    'representation': representation.wireValue,
    'baseDate': encodePaymentChangeDate(baseDate),
    'dueCents': dueCents,
    'conditionId': conditionId,
    if (composition != null) 'composition': composition,
    if (defaultMethodId != null &&
        portions.any(
          (p) =>
              p.allocations.fold<int>(0, (sum, a) => sum + a.amountCents) <
              p.amountCents,
        ))
      'defaultMethodId': defaultMethodId,
    'portions': portions
        .map((item) => (item as PaymentChangePortionModel).toJson())
        .toList(),
  };
}
