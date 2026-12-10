import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/validators/validators.dart';
import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:celta_inventario/features/validity/presentation/models/models.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ValidityRowFields extends HookConsumerWidget {
  const ValidityRowFields({
    super.key,
    required this.draft,
    required this.showErrors,
    required this.onChanged,
    required this.onDelete,
  });

  final ValidityRowDraft draft;
  final bool showErrors;
  final ValueChanged<ValidityRowDraft> onChanged;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quantityController = useTextEditingController(
      text: draft.quantityText.toBrl(3),
    );
    final notes = useTextEditingController(text: draft.notes);
    final quantityFocus = useFocusNode();
    final latestDraft = useRef(draft)..value = draft;
    final currentDate = DateTime.now();
    final date = draft.date;
    final l10n = context.l10n;
    final quantityValidator = NumberValidator(
      allowDecimal: true,
      maxDecimalHouses: 3,
      translations: l10n,
    );
    final today = brasiliaToday();
    final validate = showErrors && draft.isChanged;

    void apply(ValidityRowDraft updated) {
      latestDraft.value = updated;
      onChanged(updated);
    }

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  OutlinedButton(
                    style: const ButtonStyle(
                      maximumSize: WidgetStatePropertyAll(
                        Size(double.infinity, double.infinity),
                      ),
                    ),
                    //TODO create SecondaryButton or BaseButton.secondary
                    onPressed: () async {
                      final lastDate = DateTime(currentDate.year + 100, 12, 31);
                      final selected = await GetNewDate.get(
                        context: context,
                        insertHoursAndMinutes: false,
                        currentSelectedDate: date == null
                            ? null
                            : DateUtils.dateOnly(date),
                        minimumDate: today,
                        maximumDate: date != null && date.isAfter(lastDate)
                            ? DateUtils.dateOnly(date)
                            : lastDate,
                      );
                      if (!context.mounted || selected == null) return;
                      final updated = latestDraft.value.copyWith(
                        date: selected,
                      );
                      if (updated.hasValidDate(brasiliaToday()) &&
                          !DateUtils.isSameDay(
                            latestDraft.value.date,
                            selected,
                          )) {
                        apply(updated);
                      }
                      quantityFocus.requestFocus();
                    },
                    child: BaseText(
                      [
                        l10n.expiration,
                        if (date != null) date.formatDate(),
                      ].join(' '),
                      textAlign: .center,
                    ),
                  ),
                  if (validate && !draft.hasValidDate(today))
                    BaseText.error(l10n.invalidDate),
                ],
              ),
            ),
            gapW8,
            Expanded(
              child: BaseTextFormField(
                controller: quantityController,
                focusNode: quantityFocus,
                onChanged: (value) => apply(
                  latestDraft.value.copyWith(
                    quantityText: quantityValidator.isValid(value) ? value : '',
                  ),
                ),
                onTap: () {
                  if (!quantityFocus.hasFocus) {
                    quantityController.selection = TextSelection(
                      baseOffset: 0,
                      extentOffset: quantityController.text.length,
                    );
                  }
                },
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                labelText: l10n.quantity,
                autovalidateMode: showErrors
                    ? .always
                    : .onUserInteractionIfError,
                validator: FormValidators.compose([quantityValidator]),
              ),
            ),
          ],
        ),

        Row(
          children: [
            Expanded(
              child: BaseTextFormField(
                controller: notes,
                onChanged: (value) {
                  if (value.characters.length <= 30) {
                    apply(latestDraft.value.copyWith(notes: value));
                  }
                },
                labelText: l10n.notes,
                maxLength: 30,
                maxLines: 4,
              ),
            ),
            if (onDelete != null)
              PrimaryTextButton(
                text: l10n.removeLine,
                onPressed: onDelete,
                color: Colors.red,
                platformIcon: const PlatformIcon(
                  cupertinoIcon: CupertinoIcons.delete,
                  materialIcon: Icons.delete,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
