import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/app_sizes.dart';
import 'package:flutter/material.dart';

class PrimaryIconButton extends StatelessWidget {
  const PrimaryIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.isLoading = false,
  });

  final PlatformIcon icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final callback = onPressed;

    return IconButton(
      tooltip: tooltip,
      onPressed: callback == null || isLoading
          ? null
          : () {
              FocusManager.instance.primaryFocus?.unfocus();
              callback();
            },
      icon: isLoading
          ? SizedBox.square(
              dimension: icon.size ?? Sizes.p24,
              child: const FittedBox(child: LoadingWidget()),
            )
          : icon,
    );
  }
}
