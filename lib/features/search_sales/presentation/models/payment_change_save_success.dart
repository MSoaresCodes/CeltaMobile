import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

final class PaymentChangeSaveSuccess extends Equatable {
  final SaleMovementItemEntity? sale;

  const PaymentChangeSaveSuccess(this.sale);

  @override
  List<Object?> get props => [sale];
}
