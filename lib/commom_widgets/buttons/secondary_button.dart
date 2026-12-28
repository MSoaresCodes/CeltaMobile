import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:flutter/material.dart';

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.iconAlignment,
    this.style,
    this.unfocusOnPressed = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final PlatformIcon? icon;
  final IconAlignment? iconAlignment;
  final ButtonStyle? style;
  final bool unfocusOnPressed;

  @override
  Widget build(BuildContext context) {
    final callback = onPressed;

    const minimumWidthForIcon = 150;
    return LayoutBuilder(
      builder: (context, constraints) => OutlinedButton.icon(
        style: style,
        onPressed: callback == null || isLoading
            ? null
            : () {
                if (unfocusOnPressed) {
                  FocusManager.instance.primaryFocus?.unfocus();
                }
                callback();
              },
        icon: constraints.maxWidth > minimumWidthForIcon ? icon : null,
        iconAlignment: iconAlignment,
        label: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: isLoading ? 0 : 1,
              alwaysIncludeSemantics: true,
              child: BaseText.titleMedium(text, textAlign: TextAlign.center),
            ),
            if (isLoading)
              const Positioned.fill(child: FittedBox(child: LoadingWidget())),
          ],
        ),
      ),
    );
  }
}
