part of 'payment_change_save_outcome_entity.dart';

final class PaymentChangeRejectedEntity extends PaymentChangeSaveOutcomeEntity {
  final PaymentChangeFailureEntity failure;

  const PaymentChangeRejectedEntity(this.failure);

  @override
  List<Object?> get props => [failure];
}
