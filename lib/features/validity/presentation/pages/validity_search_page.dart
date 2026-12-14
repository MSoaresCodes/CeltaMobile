import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/presentation/pages/components/components.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ValiditySearchPage extends ConsumerWidget {
  const ValiditySearchPage({super.key, required this.enterpriseCode});
  final int enterpriseCode;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    //! update and delete buttons are shown only when the user has permission for this
    //! So, we load the permission as soon as possible
    ref.read(
      canAccessResourceStateControllerProvider(.generic, .validityUpdate),
    );
    ref.read(
      canAccessResourceStateControllerProvider(.generic, .validityDelete),
    );

    final canInsert = ref.watch(
      canAccessResourceStateControllerProvider(
        .generic,
        .validityInsert,
      ).select((permission) => permission.value == true),
    );
    final actionsProvider = validityActionsControllerProvider(enterpriseCode);
    final route = ModalRoute.of(context);
    ref.listen(actionsProvider, (_, next) {
      if (route?.isCurrent ?? true) next.showAlertDialogOnError(context);
    });
    ref.observeLoading([actionsProvider]);

    return BaseScaffold(
      isScrollable: false,
      resizeToAvoidBottomInset: true,
      floatingActionButton: canInsert
          ? FloatingActionButton(
              tooltip: context.l10n.addValidityRecords,
              onPressed: () => context.pushNamed(
                Routes.validityAddProducts.name,
                pathParameters: {'enterpriseCode': '$enterpriseCode'},
              ),
              child: const PlatformIcon(
                materialIcon: Icons.add,
                cupertinoIcon: CupertinoIcons.add,
              ),
            )
          : null,
      appBar: BaseAppBar(
        title: context.l10n.coreModulesValidity,
        selectedEnterpriseCode: enterpriseCode,
      ),
      body: Column(
        children: [
          ValiditySearchFilters(
            key: ValueKey(enterpriseCode),
            enterpriseCode: enterpriseCode,
          ),
          gapH8,
          ValidityProducts(enterpriseCode: enterpriseCode),
        ],
      ),
    );
  }
}
