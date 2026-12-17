import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeDraftModel extends PaymentChangeDraftEntity {
  PaymentChangeDraftModel._({
    required PaymentChangeAdjustmentModel? discount,
    required PaymentChangeAdjustmentModel? surcharge,
    required List<PaymentChangeGroupModel> groups,
  }) : super(discount: discount, surcharge: surcharge, groups: groups);

  factory PaymentChangeDraftModel.fromJson(Map json) =>
      PaymentChangeDraftModel._(
        discount: json['discount'] == null
            ? null
            : PaymentChangeAdjustmentModel.fromJson(json['discount'] as Map),
        surcharge: json['surcharge'] == null
            ? null
            : PaymentChangeAdjustmentModel.fromJson(json['surcharge'] as Map),
        groups: (json['groups'] as List)
            .map((item) => PaymentChangeGroupModel.fromJson(item as Map))
            .toList(),
      );

  factory PaymentChangeDraftModel.fromEntity(PaymentChangeDraftEntity entity) =>
      PaymentChangeDraftModel._(
        discount: entity.discount == null
            ? null
            : PaymentChangeAdjustmentModel.fromEntity(entity.discount!),
        surcharge: entity.surcharge == null
            ? null
            : PaymentChangeAdjustmentModel.fromEntity(entity.surcharge!),
        groups: entity.groups.map(PaymentChangeGroupModel.fromEntity).toList(),
      );

  PaymentChangeDraftEntity toEntity() => PaymentChangeDraftEntity(
    discount: (discount as PaymentChangeAdjustmentModel?)?.toEntity(),
    surcharge: (surcharge as PaymentChangeAdjustmentModel?)?.toEntity(),
    groups: groups
        .map((item) => (item as PaymentChangeGroupModel).toEntity())
        .toList(),
  );

  Map toJson() => {
    if (discount != null)
      'discount': (discount as PaymentChangeAdjustmentModel?)?.toJson(),
    if (surcharge != null)
      'surcharge': (surcharge as PaymentChangeAdjustmentModel?)?.toJson(),
    'groups': groups
        .map((item) => (item as PaymentChangeGroupModel).toJson())
        .toList(),
  };
}
