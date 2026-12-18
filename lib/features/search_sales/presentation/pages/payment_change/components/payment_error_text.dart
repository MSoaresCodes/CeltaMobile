import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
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
          child: BaseText(
            amount == null
                ? message
                : '$message (R\$ ${(amount / 100).toString().toBrl()})',
            color: Colors.red,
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
