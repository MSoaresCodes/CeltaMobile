import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/features/validity/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ValidityAddProductsPage extends HookConsumerWidget {
  const ValidityAddProductsPage({super.key, required this.enterpriseCode});

  final int enterpriseCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = validityAddProductsDraftsControllerProvider(
      enterpriseCode,
    );
    final drafts = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final actionsProvider = validityActionsControllerProvider(enterpriseCode);

    ref.listen(actionsProvider, (_, next) {
      next.showAlertDialogOnError(context);
    });
    ref.observeLoading([actionsProvider]);
    final selectedProduct = useState<ProductEntity?>(null);
    final draft = useState(ValidityRowDraft(null));
    final rowFormKey = useMemoized(GlobalKey<FormState>.new, [draft.value.id]);
    final showErrors = useState(false);
    final tab = useState(0);
    final l10n = context.l10n;

    void resetDraft() {
      draft.value = ValidityRowDraft(null);
      showErrors.value = false;
    }

    Future<bool> confirmDiscard() async {
      return await showAlertDialog(
            context: context,
            title: l10n.discardChanges,
            cancelActionText: l10n.cancel,
            defaultActionText: l10n.confirm,
          ) ==
          true;
    }

    Future<void> save() async {
      final saved = await ref
          .read(actionsProvider.notifier)
          .insertAddProductsDrafts();
      if (!context.mounted || !saved) return;
      ref.invalidate(provider);
      context.pop();
    }

    return BaseScaffold(
      onPopInvokedWithResult: drafts.hasPendingChanges
          ? () async {
              if (await confirmDiscard() && context.mounted) context.pop();
            }
          : null,
      isScrollable: false,
      resizeToAvoidBottomInset: true,
      appBar: BaseAppBar(
        title: l10n.addValidityRecords,
        selectedEnterpriseCode: enterpriseCode,
        actions: [
          PrimaryIconButton(
            onPressed: save,
            icon: const PlatformIcon(
              cupertinoIcon: CupertinoIcons.check_mark,
              materialIcon: Icons.save,
            ),
          ),
        ],
      ),

      body: IndexedStack(
        index: tab.value,
        sizing: StackFit.expand,
        children: [
          ValidityProductPicker(
            enterpriseCode: enterpriseCode,
            selected: selectedProduct.value,
            onSelected: (product) {
              final current = selectedProduct.value;
              final isSelected =
                  current?.ProductCode == product.ProductCode &&
                  current?.ProductPackingCode == product.ProductPackingCode;
              selectedProduct.value = isSelected ? null : product;
              resetDraft();
            },
            editor: Column(
              children: [
                Form(
                  key: rowFormKey,
                  child: ValidityRowFields(
                    draft: draft.value,
                    showErrors: showErrors.value,
                    onChanged: (updated) {
                      if (updated.id == draft.value.id) draft.value = updated;
                    },
                    onDelete: null,
                  ),
                ),
                PrimaryTextButton(
                  text: l10n.add,
                  onPressed: () {
                    final product = selectedProduct.value;
                    if (product == null) return;
                    if (rowFormKey.currentState?.validate() != true) {
                      showErrors.value = true;
                      return;
                    }
                    final (added, error) = controller.addRow(
                      product,
                      draft.value,
                    );
                    if (added) {
                      resetDraft();
                    } else if (error != null && error.isNotEmpty) {
                      showAlertDialog(
                        context: context,
                        title: l10n.error,
                        content: error,
                      );
                    } else {
                      showErrors.value = true;
                    }
                  },
                ),
              ],
            ),
          ),
          ValidityStagedRows(enterpriseCode: enterpriseCode, rows: drafts.rows),
        ],
      ),
      bottomNavigationBar: BaseBottomNavigationBar(
        currentIndex: tab.value,
        onTap: (index) {
          FocusScope.of(context).unfocus();
          tab.value = index;
        },
        items: [
          BaseBottomNavigationBarItem(
            label: l10n.products,
            platformIcon: const PlatformIcon(
              materialIcon: Icons.search,
              cupertinoIcon: CupertinoIcons.search,
            ),
          ),
          BaseBottomNavigationBarItem(
            label: l10n.unsavedChanges,
            badgeLabel: drafts.rows.isEmpty ? null : '${drafts.rows.length}',
            platformIcon: const PlatformIcon(
              materialIcon: Icons.list_alt,
              cupertinoIcon: CupertinoIcons.list_bullet,
            ),
          ),
        ],
      ),
    );
  }
}
