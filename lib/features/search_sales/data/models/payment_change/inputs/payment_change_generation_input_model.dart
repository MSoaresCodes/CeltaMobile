import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeGenerationInputModel
    extends PaymentChangeGenerationInputEntity {
  PaymentChangeGenerationInputModel({
    required PaymentChangeSelectionModel super.selection,
    required super.revision,
    required super.representation,
    required super.baseDate,
    required super.conditionId,
    super.amountOnly,
    PaymentChangeReplacementScheduleModel? super.replacementSchedule,
    PaymentChangeAdjustmentModel? super.discount,
    PaymentChangeAdjustmentModel? super.surcharge,
  });

  factory PaymentChangeGenerationInputModel.fromJson(Map json) =>
      PaymentChangeGenerationInputModel(
        selection: PaymentChangeSelectionModel.fromJson(json),
        revision: json['revision'] as String,
        representation: PaymentChangeRepresentation.fromWireValue(
          json['representation'],
        ),
        baseDate: decodePaymentChangeDate(json['baseDate']),
        conditionId: json['conditionId'] as int,
        amountOnly: json['amountOnly'] as bool? ?? false,
        replacementSchedule: json['replacementSchedule'] == null
            ? null
            : PaymentChangeReplacementScheduleModel.fromJson(
                json['replacementSchedule'] as Map,
              ),
        discount: json['discount'] == null
            ? null
            : PaymentChangeAdjustmentModel.fromJson(json['discount'] as Map),
        surcharge: json['surcharge'] == null
            ? null
            : PaymentChangeAdjustmentModel.fromJson(json['surcharge'] as Map),
      );

  factory PaymentChangeGenerationInputModel.fromEntity(
    PaymentChangeGenerationInputEntity entity,
  ) => PaymentChangeGenerationInputModel(
    selection: PaymentChangeSelectionModel.fromEntity(entity.selection),
    revision: entity.revision,
    representation: entity.representation,
    baseDate: entity.baseDate,
    conditionId: entity.conditionId,
    amountOnly: entity.amountOnly,
    replacementSchedule: entity.replacementSchedule == null
        ? null
        : PaymentChangeReplacementScheduleModel.fromEntity(
            entity.replacementSchedule!,
          ),
    discount: entity.discount == null
        ? null
        : PaymentChangeAdjustmentModel.fromEntity(entity.discount!),
    surcharge: entity.surcharge == null
        ? null
        : PaymentChangeAdjustmentModel.fromEntity(entity.surcharge!),
  );

  PaymentChangeGenerationInputEntity toEntity() =>
      PaymentChangeGenerationInputEntity(
        selection: (selection as PaymentChangeSelectionModel).toEntity(),
        revision: revision,
        representation: representation,
        baseDate: baseDate,
        conditionId: conditionId,
        amountOnly: amountOnly,
        replacementSchedule:
            (replacementSchedule as PaymentChangeReplacementScheduleModel?)
                ?.toEntity(),
        discount: (discount as PaymentChangeAdjustmentModel?)?.toEntity(),
        surcharge: (surcharge as PaymentChangeAdjustmentModel?)?.toEntity(),
      );

  Map toJson() => {
    ...(selection as PaymentChangeSelectionModel).toJson(),
    'revision': revision,
    'representation': representation.wireValue,
    'baseDate': encodePaymentChangeDate(baseDate),
    'conditionId': conditionId,
    if (amountOnly) 'amountOnly': true,
    if (replacementSchedule != null)
      'replacementSchedule':
          (replacementSchedule as PaymentChangeReplacementScheduleModel)
              .toJson(),
    'discount': (discount as PaymentChangeAdjustmentModel?)?.toJson(),
    'surcharge': (surcharge as PaymentChangeAdjustmentModel?)?.toJson(),
  };
}
