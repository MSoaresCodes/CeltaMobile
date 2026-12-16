import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeDraftEntity extends Equatable {
  final PaymentChangeAdjustmentEntity? discount;
  final PaymentChangeAdjustmentEntity? surcharge;
  final List<PaymentChangeGroupEntity> groups;

  PaymentChangeDraftEntity({
    required this.discount,
    required this.surcharge,
    required List<PaymentChangeGroupEntity> groups,
  }) : groups = List.unmodifiable(groups);

  @override
  List<Object?> get props => [discount, surcharge, groups];
}
