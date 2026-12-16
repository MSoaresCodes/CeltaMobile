import 'package:equatable/equatable.dart';

class PaymentChangeInstallmentLimitEntity extends Equatable {
  final int aboveCents;
  final int maximum;

  const PaymentChangeInstallmentLimitEntity({
    required this.aboveCents,
    required this.maximum,
  });

  @override
  List<Object?> get props => [aboveCents, maximum];
}
