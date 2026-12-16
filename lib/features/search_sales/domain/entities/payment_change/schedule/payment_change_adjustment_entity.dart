import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

class PaymentChangeAdjustmentEntity extends Equatable {
  final PaymentChangeAdjustmentType type;
  final int value;

  const PaymentChangeAdjustmentEntity({
    required this.type,
    required this.value,
  });

  @override
  List<Object?> get props => [type, value];
}
