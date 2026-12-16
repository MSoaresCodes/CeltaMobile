import 'package:equatable/equatable.dart';

enum PaymentChangeAdjustmentType {
  cents,

  /// The value is in basis points. For example, 250 represents 2.50%.
  percentage,
}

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
