import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/enterprise_manager/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum ModulePermissionValue { inherit, trueValue, falseValue }

class EditSubEnterprisesSegmentedButttons extends StatelessWidget {
  final void Function(int moduleId, bool? newValue) onChange;
  final List<ModulePermissionEntity> modulesToDisplay;
  final Map<int, bool?> permissionChanges;
  final bool payAllModules;
  final bool isAdminLogin;
  const EditSubEnterprisesSegmentedButttons({
    super.key,
    required this.onChange,
    required this.modulesToDisplay,
    required this.permissionChanges,
    required this.payAllModules,
    required this.isAdminLogin,
  });

  ModulePermissionValue getModulePermissionValue(bool? value) {
    if (value == true) {
      return ModulePermissionValue.trueValue;
    } else if (value == false) {
      return ModulePermissionValue.falseValue;
    } else {
      return ModulePermissionValue.inherit;
    }
  }

  bool? getValue(ModulePermissionValue value) {
    if (value == ModulePermissionValue.trueValue) return true;
    if (value == ModulePermissionValue.falseValue) return false;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    Color getThumbColor(ModulePermissionValue value) {
      if (value == ModulePermissionValue.trueValue) return Colors.green;
      if (value == ModulePermissionValue.falseValue) return Colors.red;
      return context.theme.disabledColor;
    }

    return ResponsiveListFlow(
      isSliver: true,
      itemCount: modulesToDisplay.length,
      itemBuilder: (_, index) {
        final module = modulesToDisplay[index];
        final value = payAllModules ? true : permissionChanges[module.id];

        final groupValue = getModulePermissionValue(value);

        return IgnorePointer(
          ignoring: payAllModules,
          child: _Module(
            key: ValueKey(module.id),
            value: value,
            module: module,
            groupValue: groupValue,
            onValueChanged: (newValue) {
              if (payAllModules) return;
              if (isAdminLogin) {
                onChange(module.id, getValue(newValue!));
              } else {
                showAlertDialog(
                  context: context,
                  title: context.l10n.noPermission,
                  content: context.l10n.onlyAdministratorsCanMakeThisChange,
                );
              }
            },
            thumbColor: payAllModules
                ? getThumbColor(groupValue).withAlpha(170)
                : getThumbColor(groupValue),
          ),
        );
      },
    );
  }
}

class _Module extends StatelessWidget {
  final bool? value;
  final ModulePermissionEntity module;
  final ModulePermissionValue groupValue;
  final void Function(ModulePermissionValue? newValue) onValueChanged;
  final Color thumbColor;
  const _Module({
    super.key,
    required this.value,
    required this.module,
    required this.groupValue,
    required this.onValueChanged,
    required this.thumbColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Sizes.p8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseText.titleMedium(module.name, textAlign: TextAlign.center),
            gapH8,
            CupertinoSlidingSegmentedControl<ModulePermissionValue>(
              groupValue: groupValue,
              onValueChanged: onValueChanged,
              thumbColor: thumbColor,
              children: <ModulePermissionValue, Widget>{
                ModulePermissionValue.trueValue: _Item(
                  selected: value == true,
                  message: context.l10n.enabled,
                ),
                ModulePermissionValue.inherit: _Item(
                  selected: value == null,
                  message: context.l10n.inherit,
                ),
                ModulePermissionValue.falseValue: _Item(
                  selected: value == false,
                  message: context.l10n.disabled,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final bool? selected;
  final String message;
  const _Item({required this.selected, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Sizes.p4,
        vertical: Sizes.p8,
      ),
      child: BaseText(
        message,
        color: selected == true ? Colors.white : CupertinoColors.black,
      ),
    );
  }
}
