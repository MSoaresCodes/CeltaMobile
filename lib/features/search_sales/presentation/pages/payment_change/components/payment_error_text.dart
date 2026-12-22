import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/errors/errors.dart';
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
    PaymentChangeBlockReason.noEligibleReplacementMethods ||
    PaymentChangeFailureCode.invalidAllocation => l.paymentCheckMethod,
    PaymentChangeFailureCode.invalidInstallment ||
    PaymentChangeFailureCode.invalidCondition ||
    PaymentChangeBlockReason.unavailableAtSightCondition ||
    PaymentChangeBlockReason.missingReadSaleCondition =>
      l.paymentCheckCondition,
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
