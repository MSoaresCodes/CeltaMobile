part of 'payment_change_save_outcome_entity.dart';

final class PaymentChangeCommittedEntity
    extends PaymentChangeSaveOutcomeEntity {
  final SaleMovementItemEntity? sale;

  const PaymentChangeCommittedEntity({this.sale});

  @override
  List<Object?> get props => [sale];
}
