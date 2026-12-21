import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/widgets.dart';

String paymentFeedback(BuildContext context, Object? error) {
  final l = context.l10n;
  //TODO create an extension instead of calling a method
  return switch (error) {
    PaymentValidationFailure(:final reason) => reason,
    PaymentChangeFailureCode.passwordRequired => l.paymentPasswordHint,
    PaymentChangeFailureCode.invalidPassword => l.paymentWrongPassword,
    PaymentChangeFailureCode.accessDenied => l.userLacksPermission,
    PaymentChangeFailureCode.movementNotFound => l.noSalesFound,
    PaymentChangeFailureCode.staleRevision => l.paymentSaleChanged,
    PaymentChangeFailureCode.invalidMethod ||
    PaymentChangeFailureCode.invalidAllocation => l.paymentCheckMethod,
    PaymentChangeFailureCode.invalidInstallment ||
    PaymentChangeFailureCode.invalidCondition => l.paymentCheckCondition,
    PaymentChangeFailureCode.invalidTotals => l.paymentCheckTotals,
    PaymentChangeFailureCode.invalidPaymentGroups => l.paymentInvalidGroups,
    PaymentChangeFailureCode.invalidPayment => l.paymentRejected,
    PaymentChangeBlockReason.requiresErpValidation => l.paymentRequiresErp,
    PaymentChangeFailureCode.invalidCovenant ||
    PaymentChangeBlockReason.invalidCovenant ||
    PaymentChangeFailureCode.covenantSaleBlocked => l.paymentCheckLink,
    PaymentChangeFailureCode.installmentLimit => l.paymentCheckLimit,
    PaymentChangeFailureCode.insufficientCredit => l.paymentCheckCredit,
    PaymentChangeFailureCode.invalidAdjustment => l.paymentCheckAdjustments,
    PaymentChangeFailureCode.unsupportedPrecision => l.paymentPrecision,
    PaymentChangeBlockReason.transferRequiresTitleChange =>
      l.paymentTransferBlocked,
    PaymentChangeBlockReason() ||
    PaymentChangeFailureCode.paymentChangeBlocked => l.salePaymentsReadOnly,
    _ => l.paymentFailure,
  };
}
