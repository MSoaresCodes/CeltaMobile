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
    ); //TODO review this page entirely
    final drafts = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final selectedProduct = useState<ProductEntity?>(null);
    final selectedRow = drafts.selected;
    final draft = useState(ValidityRowDraft(null));
    final rowFormKey = useMemoized(GlobalKey<FormState>.new, [draft.value.id]);
    final showErrors = useState(false);
    final tab = useState(0);
    final l10n = context.l10n;

    void resetDraft([ValidityStagedRow? row]) {
      draft.value = row?.draft ?? ValidityRowDraft(null);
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

    return BaseScaffold(
      onPopInvokedWithResult: drafts.hasPendingChanges
          ? () async {
              if (await confirmDiscard() && context.mounted) context.pop();
            }
          : null,
      isScrollable: false,
      appBar: BaseAppBar(
        title: l10n.addValidityRecords,
        selectedEnterpriseCode: enterpriseCode,
      ),

      body: IndexedStack(
        index: tab.value,
        sizing: StackFit.expand,
        children: [
          ValidityProductPicker(
            enterpriseCode: enterpriseCode,
            selected: selectedProduct.value,
            includeSelected: selectedRow != null,
            onSelected: (product) {
              final current = selectedProduct.value;
              final isSelected =
                  current?.ProductCode == product.ProductCode &&
                  current?.ProductPackingCode == product.ProductPackingCode;
              selectedProduct.value = isSelected ? null : product;
              controller.selectDraftRow(null);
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
                  ),
                ),
                PrimaryTextButton(
                  text: selectedRow != null ? l10n.confirm : l10n.add,
                  onPressed: () {
                    final product = selectedProduct.value;
                    if (product == null) return;
                    final saved =
                        rowFormKey.currentState?.validate() == true &&
                        controller.addRow(product, draft.value);
                    if (saved) {
                      resetDraft();
                    } else {
                      showErrors.value = true;
                    }
                  },
                ),
              ],
            ),
          ),
          ValidityStagedRows(
            rows: drafts.rows,
            onEdit: (row) {
              controller.selectDraftRow(row);
              final nextRow = row == selectedRow ? null : row;
              selectedProduct.value = nextRow?.product;
              resetDraft(nextRow);
              tab.value = 0;
            },
            onRemove: (row) {
              controller.remove(row);
              if (row == selectedRow) resetDraft();
            },
          ),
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
