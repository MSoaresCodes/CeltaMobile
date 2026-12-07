part of 'validity_products.dart';

class _ValidityRowFields extends HookConsumerWidget {
  const _ValidityRowFields({
    super.key,
    required this.draft,
    required this.showErrors,
  });

  final ValidityRowDraft draft;
  final bool showErrors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quantity = useTextEditingController(text: draft.quantityText);
    final notes = useTextEditingController(text: draft.notes);
    final quantityFocus = useFocusNode();
    final currentDate = DateTime.now();

    useEffect(() {
      void updateQuantity() {
        if (draft.quantityText == quantity.text) return;
        draft.quantityText = quantity.text;
      }

      void updateNotes() {
        if (draft.notes == notes.text) return;
        draft.notes = notes.text;
      }

      quantity.addListener(updateQuantity);
      notes.addListener(updateNotes);
      return () {
        quantity.removeListener(updateQuantity);
        notes.removeListener(updateNotes);
      };
    }, [draft, quantity, notes]);
    final date = draft.date;
    final l10n = context.l10n;
    final today = brasiliaToday();
    final validate = showErrors && draft.isChanged;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        OutlinedButton(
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
            draft.date = DateUtils.isSameDay(date, selected) ? date : selected;
            quantityFocus.requestFocus();
          },
          child: BaseText(
            [l10n.expiration, if (date != null) date.formatDate()].join(' '),
          ),
        ),
        if (validate && !draft.hasValidDate(today))
          BaseText.error(l10n.invalidDate),
        BaseTextFormField(
          controller: quantity,
          focusNode: quantityFocus,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          labelText: l10n.quantity,
          autovalidateMode: .onUserInteractionIfError,
          validator: FormValidators.compose([
            const NonEmptyValidator(),
            NumberValidator(allowDecimal: true, maxDecimalHouses: 3),
          ]),
        ),
        BaseTextFormField(
          controller: notes,
          labelText: l10n.notes,
          maxLength: 30,
          maxLines: 2,
        ),
      ],
    );
  }
}
