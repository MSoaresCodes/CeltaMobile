part of 'payment_change_save_outcome_entity.dart';

final class PaymentChangeConflictEntity extends PaymentChangeSaveException {
  final PaymentChangeFailureEntity failure;

  const PaymentChangeConflictEntity(this.failure);

  @override
  List<Object?> get props => [failure];
}
