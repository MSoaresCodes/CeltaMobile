import 'package:equatable/equatable.dart';

class SaleMovementQuery extends Equatable {
  final int enterpriseId;
  final DateTime billingDay;
  final int page;
  final bool cancelled;
  final String? documentNumber;

  const SaleMovementQuery.daily({
    required this.enterpriseId,
    required this.billingDay,
    this.page = 1,
    this.cancelled = false,
  }) : documentNumber = null;

  const SaleMovementQuery.details({
    required this.enterpriseId,
    required this.billingDay,
    required String this.documentNumber,
    this.page = 1,
  }) : cancelled = false;

  @override
  List<Object?> get props => [
    enterpriseId,
    billingDay,
    page,
    cancelled,
    documentNumber,
  ];
}
