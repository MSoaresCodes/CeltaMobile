import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

part 'payment_change_committed_entity.dart';
part 'payment_change_rejected_entity.dart';
part 'payment_change_conflict_entity.dart';
part 'payment_change_delivery_unknown_entity.dart';

sealed class PaymentChangeSaveOutcomeEntity extends Equatable {
  const PaymentChangeSaveOutcomeEntity();
}
