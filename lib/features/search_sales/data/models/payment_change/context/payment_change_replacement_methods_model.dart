import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeReplacementMethodsModel
    extends PaymentChangeReplacementMethodsEntity {
  PaymentChangeReplacementMethodsModel._({
    required super.representation,
    required super.atSightMethodIds,
    required super.manualMethodIds,
  });

  factory PaymentChangeReplacementMethodsModel.fromJson(Map json) =>
      PaymentChangeReplacementMethodsModel._(
        representation: PaymentChangeRepresentation.fromWireValue(
          json['representation'],
        ),
        atSightMethodIds: (json['atSightMethodIds'] as List).cast<int>(),
        manualMethodIds: (json['manualMethodIds'] as List).cast<int>(),
      );

  factory PaymentChangeReplacementMethodsModel.fromEntity(
    PaymentChangeReplacementMethodsEntity entity,
  ) => PaymentChangeReplacementMethodsModel._(
    representation: entity.representation,
    atSightMethodIds: entity.atSightMethodIds,
    manualMethodIds: entity.manualMethodIds,
  );

  PaymentChangeReplacementMethodsEntity toEntity() =>
      PaymentChangeReplacementMethodsEntity(
        representation: representation,
        atSightMethodIds: atSightMethodIds,
        manualMethodIds: manualMethodIds,
      );

  Map toJson() => {
    'representation': representation.wireValue,
    'atSightMethodIds': atSightMethodIds,
    'manualMethodIds': manualMethodIds,
  };
}
