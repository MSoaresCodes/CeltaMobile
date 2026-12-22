import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class PaymentChangeReplacementOptionsModel
    extends PaymentChangeReplacementOptionsEntity {
  PaymentChangeReplacementOptionsModel._({
    super.atSightConditionId,
    super.manualConditionId,
    super.unavailableReason,
    required List<PaymentChangeReplacementMethodsModel> groups,
  }) : super(groups: groups);

  factory PaymentChangeReplacementOptionsModel.fromJson(Map json) {
    final reason = json['unavailableReason'] as String?;
    final options = PaymentChangeReplacementOptionsModel._(
      atSightConditionId: json['atSightConditionId'] as int?,
      manualConditionId: json['manualConditionId'] as int?,
      unavailableReason: reason == null
          ? null
          : PaymentChangeBlockReason.fromWireValue(reason),
      groups: [
        for (final group in (json['groups'] as List?) ?? const [])
          PaymentChangeReplacementMethodsModel.fromJson(group as Map),
      ],
    );
    if (options.unavailableReason == null && !options.hasVerifiedConditions) {
      throw const FormatException();
    }
    return options;
  }

  factory PaymentChangeReplacementOptionsModel.fromEntity(
    PaymentChangeReplacementOptionsEntity entity,
  ) => PaymentChangeReplacementOptionsModel._(
    atSightConditionId: entity.atSightConditionId,
    manualConditionId: entity.manualConditionId,
    unavailableReason: entity.unavailableReason,
    groups: entity.groups
        .map(PaymentChangeReplacementMethodsModel.fromEntity)
        .toList(),
  );

  PaymentChangeReplacementOptionsEntity toEntity() =>
      PaymentChangeReplacementOptionsEntity(
        atSightConditionId: atSightConditionId,
        manualConditionId: manualConditionId,
        unavailableReason: unavailableReason,
        groups: [
          for (final group in groups)
            (group as PaymentChangeReplacementMethodsModel).toEntity(),
        ],
      );

  Map toJson() => {
    if (atSightConditionId != null) 'atSightConditionId': atSightConditionId,
    if (manualConditionId != null) 'manualConditionId': manualConditionId,
    if (unavailableReason != null)
      'unavailableReason': unavailableReason!.wireValue,
    if (groups.isNotEmpty)
      'groups': [
        for (final group in groups)
          (group as PaymentChangeReplacementMethodsModel).toJson(),
      ],
  };
}
