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

enum PaymentChangeAdjustmentType {
  cents('cents'),

  /// The value is in basis points. For example, 250 represents 2.50%.
  percentage('basisPoints');

  const PaymentChangeAdjustmentType(this.wireValue);

  final String wireValue;

  static PaymentChangeAdjustmentType fromWireValue(Object? value) {
    for (final type in values) {
      if (type.wireValue == value) return type;
    }
    throw const FormatException('Invalid adjustment type');
  }
}
