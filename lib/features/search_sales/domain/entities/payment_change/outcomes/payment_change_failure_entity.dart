import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:equatable/equatable.dart';

enum PaymentChangeFailureCode {
  invalidRequest,
  staleRevision,
  paymentChangeBlocked,
  accessDenied,
  movementNotFound,
  paymentContextUnavailable,
  invalidPaymentGroups,
  invalidPayment,
  invalidCovenant,
  covenantSaleBlocked,
  installmentLimit,
  passwordRequired,
  invalidPassword,
  passwordVerificationUnavailable,
  covenantCreditUnavailable,
  insufficientCredit,
  invalidMethod,
  invalidCondition,
  invalidInstallment,
  invalidAllocation,
  invalidAdjustment,
  invalidTotals,
  paymentChangeUnavailable,
  unsupportedPrecision,
  unknown,
}

class PaymentChangeFailureEntity extends Equatable {
  final PaymentChangeFailureCode code;
  final PaymentChangeBlockReason? reason;

  const PaymentChangeFailureEntity({required this.code, this.reason});

  @override
  List<Object?> get props => [code, reason];
}
