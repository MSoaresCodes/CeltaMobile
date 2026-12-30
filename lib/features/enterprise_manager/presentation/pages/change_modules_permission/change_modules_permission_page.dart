import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/features/enterprise_manager/domain/entities/entities.dart';
import 'package:celta_inventario/features/enterprise_manager/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/enterprise_manager/presentation/pages/change_modules_permission/components/components.dart';
import 'package:celta_inventario/features/enterprise_manager/providers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ChangeModulesPermissionPage extends HookConsumerWidget {
  final int enterpriseId;
  final int? subEnterpriseId;

  const ChangeModulesPermissionPage({
    super.key,
    required this.enterpriseId,
    required this.subEnterpriseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = enterprisePermissionsProvider(enterpriseId);
    final enterpriseAsync = ref.watch(provider);
    final title = subEnterpriseId == null
        ? context.l10n.globalPermissions
        : context.l10n.specificPermissions;

    final isAdminLogin = ref.watch(
      authManagerStateProvider.select(
        (s) => s.value?.email?.toLowerCase() == 'admin@celtaware.com.br',
      ),
    );

    // Listen to the action provider to show feedback and pop the page
    ref.listen(updatePermissionsControllerProvider, (previous, next) {
      next.showAlertDialogOnError(context);
      next.showToastOnSuccess(
        context,
        previous: previous,
        message: context.l10n.permissionsChangedSuccessfully,
      );
      next.doOnSuccess(previous, () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
            return;
          }
          ref.invalidate(provider);
          Navigator.of(context).pop();
        });
      });
    });

    final isGlobalChange = subEnterpriseId == null;
    final enterprise = enterpriseAsync.asData?.value;
    final keys = [enterprise?.id, subEnterpriseId];
    final subEnterprise = isGlobalChange
        ? null
        : enterprise?.subEnterprises.firstWhere(
            (se) => se.id == subEnterpriseId,
          );
    final modulesToDisplay = useMemoized(
      () =>
          subEnterprise?.modules ??
          ((enterprise?.globalModules.toList() ?? <ModulePermissionEntity>[])
            ..sort((a, b) => a.name.compareTo(b.name))),
      [enterprise, subEnterpriseId],
    );
    final permissionChanges = useValueNotifier(
      useMemoized(
        () => <int, bool?>{
          for (final module in modulesToDisplay) module.id: module.isEnabled,
        },
        keys,
      ),
      keys,
    );
    final payAllModules = useValueNotifier(
      enterprise?.payAllModules ?? false,
      keys,
    );
    final changes = useValueListenable(permissionChanges);
    final payAll = useValueListenable(payAllModules);
    final remoteHttpUrlController = useTextEditingController(
      keys: keys,
      text: enterprise?.remoteHttpUrl,
    );
    final remoteHttpsUrlController = useTextEditingController(
      keys: keys,
      text: enterprise?.remoteHttpsUrl,
    );
    final localHttpUrlController = useTextEditingController(
      keys: keys,
      text: enterprise?.localHttpUrl,
    );
    final localHttpsUrlController = useTextEditingController(
      keys: keys,
      text: enterprise?.localHttpsUrl,
    );
    final formKey = useMemoized(() => GlobalKey<FormState>());

    return BaseScaffold(
      isScrollable: false,
      appBar: BaseAppBar(
        title: title,
        actions: [
          if (enterprise != null && !enterpriseAsync.isLoading)
            SaveButton(
              enterpriseId: enterprise.id,
              subEnterpriseId: subEnterpriseId,
              permissionChanges: changes,
              remoteHttpUrlController: remoteHttpUrlController,
              localHttpUrlController: localHttpUrlController,
              localHttpsUrlController: localHttpsUrlController,
              remoteHttpsUrlController: remoteHttpsUrlController,
              formKey: formKey,
              isGlobalChange: isGlobalChange,
              payAllModules: isGlobalChange && isAdminLogin ? payAll : null,
              isDisabled: !isGlobalChange && enterprise.payAllModules,
            ),
        ],
      ),
      body: AsyncValueWidget<EnterprisePermissionEntity?>(
        value: enterpriseAsync,
        tryAgain: () => ref.invalidate(provider),
        data: (data) {
          if (data == null) {
            return Center(child: BaseText(context.l10n.companyNotFound2));
          }
          return ModulesPermissionForm(
            scopeName: subEnterprise == null
                ? data.name
                : '${subEnterprise.personalizedCode} - ${subEnterprise.name}',
            isAdminLogin: isAdminLogin,
            modulesToDisplay: modulesToDisplay,
            permissionChanges: changes,
            onChange: (id, enabled) => permissionChanges.value = {
              ...permissionChanges.value,
              id: enabled,
            },
            payAllModules: isGlobalChange ? payAll : data.payAllModules,
            onPayAllChanged: (value) => payAllModules.value = value == true,
            urlFields: isGlobalChange
                ? Form(
                    key: formKey,
                    child: UrlsFields(
                      remoteHttpUrlController: remoteHttpUrlController,
                      remoteHttpsUrlController: remoteHttpsUrlController,
                      localHttpUrlController: localHttpUrlController,
                      localHttpsUrlController: localHttpsUrlController,
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }
}
