import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_cost/domain/entity/entity.dart';
import 'package:celta_inventario/features/adjust_cost/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_cost/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ProductItem extends HookConsumerWidget {
  static const displayOptions = ProductSearchDisplayOptionsEntity(
    hidePrice: true,
    hideStock: true,
    hideWholesale: true,
  );

  final ProductSummaryEntity product;
  final SearchProductKey searchKey;
  const ProductItem({
    super.key,
    required this.product,
    required this.searchKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = selectedCostProductControllerProvider(searchKey);
    final canEdit =
        product.canAdjustCost &&
        product.identity.enterpriseCode == searchKey.enterpriseCode;
    final selected =
        canEdit && ref.watch(selection.select((key) => key == product.rowKey));
    useAutomaticKeepAlive(wantKeepAlive: selected);
    void toggle() => ref.read(selection.notifier).toggle(product.rowKey);

    return ProductSummaryCard(
      product: product,
      searchKey: searchKey,
      options: displayOptions,
      onTap: canEdit ? toggle : null,
      trailing: canEdit
          ? SelectedIconIndicator(selected: selected, onTap: toggle)
          : null,
      bottom: selected ? _CostEditor(product: product) : null,
    );
  }
}

class _CostEditor extends HookConsumerWidget {
  final ProductSummaryEntity product;
  const _CostEditor({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final input = useTextEditingController();
    final focus = useFocusNode();
    final formKey = useMemoized(GlobalKey<FormState>.new);
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) focus.requestFocus();
      });
      return null;
    }, [focus]);

    void confirm() {
      if (formKey.currentState?.validate() != true) return;
      ref
          .read(
            confirmAdjustCostControllerProvider(
              product.identity.enterpriseCode,
            ).notifier,
          )
          .confirm(product, input.text.toDouble()!);
    }

    return Padding(
      padding: const EdgeInsets.all(Sizes.p8),
      child: Row(
        children: [
          Flexible(
            flex: 2,
            child: Form(
              key: formKey,
              child: UpdateCostField(
                controller: input,
                focusNode: focus,
                onSubmit: confirm,
              ),
            ),
          ),
          gapW16,
          Expanded(
            child: PrimaryButton(
              text: context.l10n.confirm,
              onPressed: confirm,
            ),
          ),
        ],
      ),
    );
  }
}
