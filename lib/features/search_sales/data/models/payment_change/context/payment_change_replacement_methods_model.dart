import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeReplacementMethodsModel
    extends PaymentChangeReplacementMethodsEntity {
  PaymentChangeReplacementMethodsModel._({
    required super.representation,
    required super.atSightMethods,
    required super.manualMethods,
  });

  factory PaymentChangeReplacementMethodsModel.fromJson(Map json) =>
      PaymentChangeReplacementMethodsModel._(
        representation: PaymentChangeRepresentation.fromWireValue(
          json['representation'],
        ),
        atSightMethods: (json['atSightMethods'] as List)
            .map((e) => PaymentChangeReplacementMethodModel.fromJson(e))
            .toList(),
        manualMethods: (json['manualMethods'] as List)
            .map((e) => PaymentChangeReplacementMethodModel.fromJson(e))
            .toList(),
      );

  factory PaymentChangeReplacementMethodsModel.fromEntity(
    PaymentChangeReplacementMethodsEntity entity,
  ) => PaymentChangeReplacementMethodsModel._(
    representation: entity.representation,
    atSightMethods: entity.atSightMethods
        .map(PaymentChangeReplacementMethodModel.fromEntity)
        .toList(),
    manualMethods: entity.manualMethods
        .map(PaymentChangeReplacementMethodModel.fromEntity)
        .toList(),
  );

  PaymentChangeReplacementMethodsEntity toEntity() =>
      PaymentChangeReplacementMethodsEntity(
        representation: representation,
        atSightMethods: atSightMethods
            .map((e) => (e as PaymentChangeReplacementMethodModel).toEntity())
            .toList(),
        manualMethods: manualMethods
            .map((e) => (e as PaymentChangeReplacementMethodModel).toEntity())
            .toList(),
      );

  Map toJson() => {
    'representation': representation.wireValue,
    'atSightMethods': atSightMethods
        .map((e) => PaymentChangeReplacementMethodModel.fromEntity(e).toJson())
        .toList(),
    'manualMethods': manualMethods
        .map((e) => PaymentChangeReplacementMethodModel.fromEntity(e).toJson())
        .toList(),
  };
}
