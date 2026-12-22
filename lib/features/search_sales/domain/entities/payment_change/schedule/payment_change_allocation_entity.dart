import 'package:equatable/equatable.dart';

class PaymentChangeAllocationEntity extends Equatable {
  final int id;
  final int methodId;
  final String? methodDescription;
  final int amountCents;

  const PaymentChangeAllocationEntity({
    this.id = 0,
    required this.methodId,
    this.methodDescription,
    required this.amountCents,
  });

  @override
  List<Object?> get props => [id, methodId, methodDescription, amountCents];
}
