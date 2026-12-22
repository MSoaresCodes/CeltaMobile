import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeReplacementScheduleModel
    extends PaymentChangeReplacementScheduleEntity {
  PaymentChangeReplacementScheduleModel._({
    required super.count,
    required super.firstDueDate,
    super.intervalDays,
  });

  factory PaymentChangeReplacementScheduleModel.fromJson(Map json) =>
      PaymentChangeReplacementScheduleModel._(
        count: json['count'] as int,
        firstDueDate: decodePaymentChangeDate(json['firstDueDate']),
        intervalDays: json['intervalDays'] as int?,
      );

  factory PaymentChangeReplacementScheduleModel.fromEntity(
    PaymentChangeReplacementScheduleEntity entity,
  ) => PaymentChangeReplacementScheduleModel._(
    count: entity.count,
    firstDueDate: entity.firstDueDate,
    intervalDays: entity.intervalDays,
  );

  PaymentChangeReplacementScheduleEntity toEntity() =>
      PaymentChangeReplacementScheduleEntity(
        count: count,
        firstDueDate: firstDueDate,
        intervalDays: intervalDays,
      );

  Map toJson() => {
    'count': count,
    'firstDueDate': encodePaymentChangeDate(firstDueDate),
    'intervalDays': ?intervalDays,
  };
}
