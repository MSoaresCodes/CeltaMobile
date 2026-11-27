import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ModuleName extends StatelessWidget {
  const ModuleName({super.key, required this.module});

  final Modules module;

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.moduleName(module),
      textAlign: TextAlign.center,
      style: context.theme.textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 2,
    );
  }
}
