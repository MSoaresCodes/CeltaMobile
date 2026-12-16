import 'package:equatable/equatable.dart';

class SaleMovementQuery extends Equatable {
  final int enterpriseId;
  final DateTime billingDay;
  final int page;
  final bool cancelled;
  final String? documentNumber;
  final int? movementId;
  final bool includesDetails;

  const SaleMovementQuery.daily({
    required this.enterpriseId,
    required this.billingDay,
    this.page = 1,
    this.cancelled = false,
    this.documentNumber,
  }) : movementId = null,
       includesDetails = false;

  const SaleMovementQuery.details({
    required this.enterpriseId,
    required this.billingDay,
    required String this.documentNumber,
    this.movementId,
    this.page = 1,
  }) : cancelled = false,
       includesDetails = true;

  @override
  List<Object?> get props => [
    enterpriseId,
    billingDay,
    page,
    cancelled,
    documentNumber,
    movementId,
    includesDetails,
  ];
}
