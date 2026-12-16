import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

sealed class PaymentChangeSaveOutcomeEntity extends Equatable {
  const PaymentChangeSaveOutcomeEntity();
}

final class PaymentChangeCommittedEntity
    extends PaymentChangeSaveOutcomeEntity {
  final SaleMovementItemEntity? sale;

  const PaymentChangeCommittedEntity({this.sale});

  @override
  List<Object?> get props => [sale];
}

final class PaymentChangeRejectedEntity extends PaymentChangeSaveOutcomeEntity {
  final PaymentChangeFailureEntity failure;

  const PaymentChangeRejectedEntity(this.failure);

  @override
  List<Object?> get props => [failure];
}

final class PaymentChangeConflictEntity extends PaymentChangeSaveOutcomeEntity {
  final PaymentChangeFailureEntity failure;

  const PaymentChangeConflictEntity(this.failure);

  @override
  List<Object?> get props => [failure];
}

/// The client could not establish whether Commerce committed the change.
final class PaymentChangeDeliveryUnknownEntity
    extends PaymentChangeSaveOutcomeEntity {
  const PaymentChangeDeliveryUnknownEntity();

  @override
  List<Object?> get props => const [];
}
