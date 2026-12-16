import 'package:equatable/equatable.dart';

class PaymentChangeAllocationEntity extends Equatable {
  final int id;
  final int methodId;
  final int amountCents;

  const PaymentChangeAllocationEntity({
    required this.id,
    required this.methodId,
    required this.amountCents,
  });

  @override
  List<Object?> get props => [id, methodId, amountCents];
}
