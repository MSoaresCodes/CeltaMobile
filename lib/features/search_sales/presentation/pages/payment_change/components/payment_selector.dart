import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class PaymentSelector extends HookConsumerWidget {
  final String label;
  final int? selected;
  final List<PaymentChangeReplacementMethodEntity> methods;
  final ValueChanged<int> onChanged;
  const PaymentSelector({
    super.key,
    required this.label,
    required this.selected,
    required this.methods,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = ref.watch(
      paymentChangeContextControllerProvider.select(
        (session) => session.value?.context.replacementOptions,
      ),
    );
    final restricted =
        options?.restrictedMethods ??
        const <PaymentChangeReplacementMethodEntity>[];
    final reset = useState(0);
    final muted = context.theme.colorScheme.onSurfaceVariant;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: Sizes.p12),
      child: BaseDropDown<int>(
        key: ValueKey((selected, reset.value)),
        label: label,
        showLabelAtTopLeft: true,
        selectedItem: selected,
        items:
            [
              for (final method in methods)
                DropdownMenuItem(
                  key: ValueKey(method.description),
                  value: method.id,
                  child: BaseText.title(method.description, maxLines: 1),
                ),
              for (final method in restricted)
                DropdownMenuItem(
                  key: ValueKey(method.description),
                  value: method.id,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PlatformIcon(
                        cupertinoIcon: CupertinoIcons.lock,
                        materialIcon: Icons.lock_outline,
                        color: muted,
                        size: Sizes.p16,
                      ),
                      gapW4,
                      Flexible(
                        child: BaseText.title(
                          method.description,
                          maxLines: 1,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
            ]..sort(
              (a, b) => (a.key?.toString() ?? '').compareTo(
                (b.key?.toString() ?? ''),
              ),
            ),
        onChanged: (id) {
          final blocked = restricted
              .where((method) => method.id == id)
              .firstOrNull;
          if (blocked == null) {
            onChanged(id);
            return;
          }
          // BaseDropDown updates its form field before invoking this callback.
          reset.value++;
          final reason = options?.restrictionDescription;
          showAlertDialog(
            context: context,
            title: l.paymentMethodUnavailable,
            content: reason == null || reason.isEmpty
                ? l.paymentMethodRestricted(blocked.description)
                : l.paymentMethodRestrictedReason(blocked.description, reason),
            defaultActionText: l.ok,
          );
        },
      ),
    );
  }
}
