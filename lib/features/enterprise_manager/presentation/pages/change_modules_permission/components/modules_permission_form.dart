import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/enterprise_manager/domain/entities/entities.dart';
import 'package:celta_inventario/features/enterprise_manager/presentation/pages/change_modules_permission/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';

class ModulesPermissionForm extends StatelessWidget {
  final String scopeName;
  final bool isAdminLogin;
  final List<ModulePermissionEntity> modulesToDisplay;
  final Map<int, bool?> permissionChanges;
  final void Function(int, bool?) onChange;
  final bool payAllModules;
  final ValueChanged<bool?> onPayAllChanged;
  final Widget? urlFields;

  const ModulesPermissionForm({
    super.key,
    required this.scopeName,
    required this.isAdminLogin,
    required this.modulesToDisplay,
    required this.permissionChanges,
    required this.onChange,
    required this.payAllModules,
    required this.onPayAllChanged,
    required this.urlFields,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: BaseText.titleMedium(
            scopeName.toUpperCase(),
            textAlign: TextAlign.center,
          ),
        ),
        gapSliverH16,
        if (urlFields != null) ...[
          SliverToBoxAdapter(child: urlFields),
          gapSliverH8,
          SliverToBoxAdapter(
            child: BaseCheckBox(
              name: context.l10n.payAllModules,
              enabled: payAllModules,
              onChanged: isAdminLogin ? onPayAllChanged : null,
            ),
          ),
          gapSliverH8,
          EditEnterpriseSwitch(
            payAllModules: payAllModules,
            isAdminLogin: isAdminLogin,
            onChange: onChange,
            modulesToDisplay: modulesToDisplay,
            permissionChanges: permissionChanges,
          ),
        ] else ...[
          if (payAllModules)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(Sizes.p8),
                child: BaseText(
                  context.l10n.allModulesEnabledByEnterprise,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          EditSubEnterprisesSegmentedButttons(
            payAllModules: payAllModules,
            isAdminLogin: isAdminLogin,
            onChange: onChange,
            modulesToDisplay: modulesToDisplay,
            permissionChanges: permissionChanges,
          ),
        ],
      ],
    );
  }
}
