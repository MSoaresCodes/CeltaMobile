import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DefaultDeleteIcon extends StatelessWidget {
  final TextEditingController controller;
  const DefaultDeleteIcon({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return PrimaryIconButton(
      onPressed: controller.clear,
      icon: const PlatformIcon(
        cupertinoIcon: CupertinoIcons.delete,
        materialIcon: Icons.delete,
        color: Colors.red,
      ),
    );
  }
}
