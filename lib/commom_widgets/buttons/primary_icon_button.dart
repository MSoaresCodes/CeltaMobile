import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/app_sizes.dart';
import 'package:flutter/material.dart';

class PrimaryIconButton extends StatelessWidget {
  const PrimaryIconButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.isLoading = false,
    this.padding,
    this.constraints,
    this.visualDensity,
    this.focusNode,
    this.color,
    this.unfocusOnPressed = false,
  });

  final Widget icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final bool isLoading;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final VisualDensity? visualDensity;
  final FocusNode? focusNode;
  final Color? color;
  final bool unfocusOnPressed;

  Widget _coloredIcon(Color color) {
    final child = icon;
    if (child is PlatformIcon) {
      return child.copyWith(color: color);
    }
    return ColorFiltered(
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final callback = onPressed;
    final iconColor = color;

    return IconButton(
      tooltip: tooltip,
      padding: padding,
      constraints: constraints,
      visualDensity: visualDensity,
      focusNode: focusNode,
      onPressed: callback == null || isLoading
          ? null
          : () {
              if (unfocusOnPressed) {
                FocusManager.instance.primaryFocus?.unfocus();
              }
              callback();
            },
      icon: isLoading
          ? SizedBox.square(
              dimension: switch (icon) {
                PlatformIcon(:final size) ||
                Icon(:final size) => size ?? Sizes.p24,
                _ => Sizes.p24,
              },
              child: const FittedBox(child: LoadingWidget()),
            )
          : iconColor == null
          ? icon
          : _coloredIcon(iconColor),
    );
  }
}
