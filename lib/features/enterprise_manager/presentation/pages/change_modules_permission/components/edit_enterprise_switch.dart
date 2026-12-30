import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/enterprise_manager/domain/entities/entities.dart';
import 'package:flutter/material.dart';

class EditEnterpriseSwitch extends StatelessWidget {
  final void Function(int moduleId, bool? newValue) onChange;
  final List<ModulePermissionEntity> modulesToDisplay;
  final Map<int, bool?> permissionChanges;
  final bool payAllModules;
  final bool isAdminLogin;
  const EditEnterpriseSwitch({
    super.key,
    required this.onChange,
    required this.modulesToDisplay,
    required this.permissionChanges,
    required this.payAllModules,
    required this.isAdminLogin,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveListFlow(
      isSliver: true,
      itemCount: modulesToDisplay.length,
      itemBuilder: (_, index) {
        final module = modulesToDisplay[index];
        final value = payAllModules ? true : permissionChanges[module.id];

        return _ModuleItem(
          key: ValueKey(module.id),
          value: value,
          onChanged: isAdminLogin && !payAllModules
              ? (newValue) => onChange(module.id, newValue)
              : null,
          module: module,
        );
      },
    );
  }
}

class _ModuleItem extends StatelessWidget {
  final bool? value;
  final void Function(bool)? onChanged;
  final ModulePermissionEntity module;
  const _ModuleItem({
    super.key,
    required this.value,
    required this.onChanged,
    required this.module,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        child: SwitchListTile(
          thumbColor: value == true
              ? const WidgetStatePropertyAll(Colors.green)
              : null,
          trackColor: value == true
              ? WidgetStatePropertyAll(Colors.green.shade100)
              : null,
          inactiveThumbColor: Colors.redAccent,
          inactiveTrackColor: Colors.red.shade100,
          dense: true,
          title: BaseText(module.name),
          value: value ?? false, // Default global to false
          onChanged: onChanged,
        ),
      ),
    );
  }
}
