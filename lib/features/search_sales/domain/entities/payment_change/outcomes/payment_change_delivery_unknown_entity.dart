part of 'payment_change_save_outcome_entity.dart';

/// The client could not establish whether Commerce committed the change.
final class PaymentChangeDeliveryUnknownEntity
    extends PaymentChangeSaveOutcomeEntity {
  final PaymentChangeFailureEntity? failure;

  const PaymentChangeDeliveryUnknownEntity({this.failure});

  @override
  List<Object?> get props => [failure];
}
