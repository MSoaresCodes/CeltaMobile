import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class PaymentErrorText extends HookWidget {
  final String message;
  final int? cents;
  const PaymentErrorText(this.message, {super.key, this.cents});

  @override
  Widget build(BuildContext context) {
    final amount = cents;

    const warning = PlatformIcon(
      cupertinoIcon: CupertinoIcons.exclamationmark_triangle_fill,
      materialIcon: Icons.warning_rounded,
      color: Colors.red,
      size: Sizes.p20,
    );
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final pulse = useAnimationController(
      duration: const Duration(milliseconds: 800),
    );
    useEffect(() {
      if (!reducedMotion) pulse.repeat(reverse: true);
      return () => pulse.stop();
    }, [pulse, reducedMotion]);

    return Row(
      mainAxisAlignment: amount == null
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        Flexible(
          child: BaseText.error(
            amount == null
                ? message
                : '$message (R\$ ${(amount / 100).toString().toBrl()})',
            fontWeight: FontWeight.w600,
          ),
        ),
        gapW4,
        if (reducedMotion)
          warning
        else
          ScaleTransition(
            scale: pulse
                .drive(CurveTween(curve: Curves.easeInOut))
                .drive(Tween(begin: 0.75, end: 1.0)),
            child: warning,
          ),
      ],
    );
  }
}

extension PaymentFeedback on AppLocalizations {
  String paymentContextFeedback(PaymentChangeContextEntity? context) {
    final description = context?.saleBlockDescription;
    if (context?.reason == PaymentChangeBlockReason.customerSaleBlocked &&
        description != null &&
        description.isNotEmpty) {
      return paymentCustomerSaleBlockedReason(description);
    }
    return paymentFeedback(context?.reason);
  }

  String paymentFeedback(Object? error) => switch (error) {
    PaymentValidationFailure(:final reason) => reason,
    PaymentChangeFailureCode.passwordRequired => paymentPasswordHint,
    PaymentChangeFailureCode.invalidPassword => paymentWrongPassword,
    PaymentChangeFailureCode.accessDenied => userLacksPermission,
    PaymentChangeFailureCode.movementNotFound => noSalesFound,
    PaymentChangeFailureCode.staleRevision => paymentSaleChanged,
    PaymentChangeFailureCode.invalidMethod ||
    PaymentChangeFailureCode.invalidAllocation => paymentCheckMethod,
    PaymentChangeFailureCode.invalidInstallment ||
    PaymentChangeFailureCode.invalidCondition => paymentCheckCondition,
    PaymentChangeFailureCode.invalidTotals => paymentCheckTotals,
    PaymentChangeFailureCode.invalidPaymentGroups => paymentInvalidGroups,
    PaymentChangeFailureCode.invalidPayment => paymentRejected,
    PaymentChangeFailureCode.invalidCovenant ||
    PaymentChangeFailureCode.covenantSaleBlocked => paymentCheckLink,
    PaymentChangeFailureCode.installmentLimit => paymentCheckLimit,
    PaymentChangeFailureCode.insufficientCredit => paymentCheckCredit,
    PaymentChangeFailureCode.invalidAdjustment => paymentCheckAdjustments,
    PaymentChangeFailureCode.unsupportedPrecision => paymentPrecision,
    PaymentChangeBlockReason reason => _blockMessage(reason),
    PaymentChangeFailureCode.paymentChangeBlocked => salePaymentsReadOnly,
    _ => paymentFailure,
  };

  String _blockMessage(PaymentChangeBlockReason reason) => switch (reason) {
    PaymentChangeBlockReason.saleCancelled => paymentSaleCancelled,
    PaymentChangeBlockReason.missingFinancialRecords =>
      paymentMissingFinancialRecords,
    PaymentChangeBlockReason.unsupportedCustomer => paymentUnsupportedCustomer,
    PaymentChangeBlockReason.inactiveCustomer => paymentInactiveCustomer,
    PaymentChangeBlockReason.invalidCustomer => paymentInvalidCustomer,
    PaymentChangeBlockReason.unsupportedSchedule => paymentUnsupportedSchedule,
    PaymentChangeBlockReason.missingReadSaleCondition =>
      paymentMissingReadSaleCondition,
    PaymentChangeBlockReason.unavailableAtSightCondition =>
      paymentUnavailableAtSightCondition,
    PaymentChangeBlockReason.noEligibleReplacementMethods =>
      paymentNoEligibleReplacementMethods,
    PaymentChangeBlockReason.invalidCovenant => paymentInvalidCovenant,
    PaymentChangeBlockReason.transferRequiresTitleChange =>
      paymentTransferBlocked,
    PaymentChangeBlockReason.requiresErpValidation => paymentRequiresErp,
    PaymentChangeBlockReason.financialInstallmentSettled =>
      paymentFinancialInstallmentSettled,
    PaymentChangeBlockReason.financialInstallmentBlocked =>
      paymentFinancialInstallmentBlocked,
    PaymentChangeBlockReason.financialBankDocument =>
      paymentFinancialBankDocument,
    PaymentChangeBlockReason.financialBankRemittance =>
      paymentFinancialBankRemittance,
    PaymentChangeBlockReason.financialCovenantAssessment =>
      paymentFinancialCovenantAssessment,
    PaymentChangeBlockReason.financialCovenantClosing =>
      paymentFinancialCovenantClosing,
    PaymentChangeBlockReason.financialTitleRenegotiated =>
      paymentFinancialTitleRenegotiated,
    PaymentChangeBlockReason.financialTitleVerificationFailed =>
      paymentFinancialTitleVerificationFailed,
    PaymentChangeBlockReason.customerSaleBlocked => paymentCustomerSaleBlocked,
    PaymentChangeBlockReason.unknown => salePaymentsReadOnly,
  };
}
