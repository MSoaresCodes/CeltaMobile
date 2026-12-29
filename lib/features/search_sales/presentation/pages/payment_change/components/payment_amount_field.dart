import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class PaymentAmountField extends HookWidget {
  final int? initial;
  final ValueChanged<int?> onChanged;
  final bool allowZero;
  final VoidCallback? onSubmit;
  const PaymentAmountField({
    super.key,
    required this.initial,
    required this.onChanged,
    required this.onSubmit,
    this.allowZero = false,
  });

  @override
  Widget build(BuildContext context) {
    final field = useTextEditingController(
      text: initial == null
          ? ''
          : initial!.formatHundredths().toBrl().replaceAll(RegExp('\\.'), ''),
    );
    final focusNode = useFocusNode();
    return BaseTextFormField(
      controller: field,
      focusNode: focusNode,
      labelText: context.l10n.amount,
      onFieldSubmitted: (_) => onSubmit?.call(),
      onTap: () {
        if (!focusNode.hasFocus) {
          field.selection = TextSelection(
            baseOffset: 0,
            extentOffset: field.text.length,
          );
        }
      },
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (text) => onChanged(text.toHundredths()),
      validator: (text) {
        final amount = (text ?? '').toHundredths();
        return amount == null || (!allowZero && amount == 0)
            ? context.l10n.paymentInvalidAmount
            : null;
      },
    );
  }
}
