part of 'validity_products.dart';

class _ValidityRowFields extends HookConsumerWidget {
  const _ValidityRowFields({
    required this.draftsProvider,
    required this.index,
    required this.showErrors,
  });

  final ValidityDraftsControllerProvider draftsProvider;
  final int index;
  final bool showErrors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(
      draftsProvider.select((s) => s?.rows.elementAtOrNull(index)),
    );
    final quantity = useTextEditingController(text: draft?.quantityText);
    final notes = useTextEditingController(text: draft?.notes);
    final quantityFocus = useFocusNode();
    final currentDate = DateTime.now();

    useEffect(() {
      void updateQuantity() {
        final current = ref.read(draftsProvider)?.rows.elementAtOrNull(index);
        if (current == null || current.quantityText == quantity.text) return;
        ref
            .read(draftsProvider.notifier)
            .updateRow(index, current.copyWith(quantityText: quantity.text));
      }

      void updateNotes() {
        final current = ref.read(draftsProvider)?.rows.elementAtOrNull(index);
        if (current == null || current.notes == notes.text) return;
        ref
            .read(draftsProvider.notifier)
            .updateRow(index, current.copyWith(notes: notes.text));
      }

      quantity.addListener(updateQuantity);
      notes.addListener(updateNotes);
      return () {
        quantity.removeListener(updateQuantity);
        notes.removeListener(updateNotes);
      };
    }, [draftsProvider, index, quantity, notes]);
    if (draft == null) return const SizedBox.shrink();
    final date = draft.date;
    final l10n = context.l10n;
    final today = brasiliaToday();
    final validate = showErrors && draft.isChanged;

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
                      final rows = ref.read(draftsProvider)?.rows;
                      final currentIndex =
                          rows?.indexWhere((row) => row.id == draft.id) ?? -1;
                      if (rows == null || currentIndex < 0) return;
                      final current = rows[currentIndex];
                      if (!DateUtils.isSameDay(current.date, selected)) {
                        ref
                            .read(draftsProvider.notifier)
                            .updateRow(
                              currentIndex,
                              current.copyWith(date: selected),
                            );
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
                controller: quantity,
                focusNode: quantityFocus,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                labelText: l10n.quantity,
                autovalidateMode: .onUserInteractionIfError,
                validator: FormValidators.compose([
                  NumberValidator(allowDecimal: true, maxDecimalHouses: 3),
                ]),
              ),
            ),
          ],
        ),

        BaseTextFormField(
          controller: notes,
          labelText: l10n.notes,
          maxLength: 30,
          maxLines: 4,
        ),
      ],
    );
  }
}
