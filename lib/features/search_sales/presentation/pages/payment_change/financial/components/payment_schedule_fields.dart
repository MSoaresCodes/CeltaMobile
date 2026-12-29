part of '../payment_financial_page.dart';

class _PaymentScheduleFields extends HookConsumerWidget {
  const _PaymentScheduleFields({required this.action});
  final ValueNotifier<PaymentScheduleAction?> action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(paymentChangeDraftControllerProvider)!;
    final group = state.activeGroup!;
    final atSightId = ref.watch(
      paymentChangeContextControllerProvider.select(
        (s) => s.value?.context.replacementOptions?.atSightConditionId,
      ),
    );
    final editorProvider = paymentChangeEditorControllerProvider;
    final form = useMemoized(GlobalKey<FormState>.new);
    final countController = useTextEditingController(
      text: group.portions.isEmpty ? '1' : group.portions.length.toString(),
    );
    final countFocusNode = useFocusNode();
    final enteredCount = int.tryParse(useValueListenable(countController).text);
    final showInterval = (enteredCount ?? 0) > 1;
    final firstDueDate = useState(
      group.portions.firstOrNull?.dueDate ?? group.baseDate,
    );
    final interval = useTextEditingController(
      text: group.portions.length > 1
          ? group.portions[1].dueDate
                .difference(group.portions.first.dueDate)
                .inDays
                .toString()
          : '',
    ); //boleto is not being shown anymore
    final enteredInterval = int.tryParse(useValueListenable(interval).text);
    final edits = ref.read(paymentChangeDraftControllerProvider.notifier);
    final accepted = state.generatedGroups.contains(group.representation);
    final unchanged =
        accepted &&
        enteredCount == group.portions.length &&
        firstDueDate.value == group.portions.first.dueDate &&
        (!showInterval ||
            enteredInterval ==
                group.portions[1].dueDate
                    .difference(group.portions.first.dueDate)
                    .inDays);
    final busy = ref.watch(editorProvider.select((value) => value.isLoading));
    void resume() => edits.openGroup(state.activePosition);
    final inputFormatters = [FilteringTextInputFormatter.digitsOnly];

    Future<void> selectFirstDueDate() async {
      final date = await GetNewDate.get(
        context: context,
        insertHoursAndMinutes: false,
        currentSelectedDate: DateUtils.dateOnly(firstDueDate.value),
        minimumDate: DateUtils.dateOnly(group.baseDate),
        maximumDate: DateTime(9999, 12, 31),
      );
      if (context.mounted && date != null) firstDueDate.value = date;
    }

    Future<void> generate() async {
      if (form.currentState?.validate() != true) return;
      FocusManager.instance.primaryFocus?.unfocus();
      final installmentCount = enteredCount;
      if (installmentCount == null ||
          (showInterval && enteredInterval == null)) {
        return;
      }
      final schedule = PaymentChangeReplacementScheduleEntity(
        count: installmentCount,
        firstDueDate: firstDueDate.value,
        intervalDays: showInterval ? enteredInterval : null,
      );
      final session = ref.read(paymentChangeContextControllerProvider);
      if (group.defaultMethodId != null ||
          group.portions.any((row) => row.allocations.isNotEmpty)) {
        final confirmed = await showAlertDialog(
          context: context,
          title: l.paymentGenerateInstallments,
          content: l.paymentReplaceSchedule,
          cancelActionText: l.cancel,
          defaultActionText: l.confirm,
        );
        if (!context.mounted ||
            confirmed != true ||
            !identical(
              ref.read(paymentChangeContextControllerProvider),
              session,
            ) ||
            !identical(ref.read(paymentChangeDraftControllerProvider), state)) {
          return;
        }
      }
      await ref.read(editorProvider.notifier).generateInstallments(schedule);
    }

    final VoidCallback submit = unchanged ? resume : generate;
    useEffect(
      () {
        var active = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!active) return;
          action.value = busy || state.groupsNeedingRecalculation.isNotEmpty
              ? null
              : (unchanged: unchanged, submit: submit);
        });
        return () => active = false;
      },
      [action, state, busy, enteredCount, enteredInterval, firstDueDate.value],
    );

    if (state.groupsNeedingRecalculation.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaymentMoney(l.paymentNetDue, state.activeDueCents),
          PrimaryButton(
            text: l.tryAgain,
            isLoading: busy,
            onPressed: ref.read(editorProvider.notifier).recalculate,
          ),
        ],
      );
    }
    return Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaymentMoney(
            state.activeDueCents == null
                ? l.paymentLastConfirmedDue
                : l.paymentNetDue,
            group.dueCents,
          ),
          if (accepted &&
              group.portions.length == 1 &&
              atSightId == group.conditionId)
            TitleAndSubTitle(
              title: l.paymentTerms,
              subTitle: l.immediatePayment,
            ),
          gapH8,
          BaseTextFormField(
            controller: countController,
            focusNode: countFocusNode,
            labelText: l.paymentInstallmentCount,
            keyboardType: TextInputType.number,
            inputFormatters: inputFormatters,
            onTap: () {
              if (!countFocusNode.hasFocus) {
                countController.selection = TextSelection(
                  baseOffset: 0,
                  extentOffset: countController.text.length,
                );
              }
            },
            validator: FormValidators.compose([
              NumberValidator(allowDecimal: false),
            ]),
            maxLength: null,
          ),
          gapH8,
          SecondaryButton(
            onPressed: selectFirstDueDate,
            text: [
              l.paymentFirstDueDate,
              firstDueDate.value.formatDate(),
            ].join(' '),
          ),
          if (showInterval) ...[
            gapH8,
            BaseTextFormField(
              controller: interval,
              labelText: l.paymentIntervalDays,
              onFieldSubmitted: (_) => generate(),
              keyboardType: TextInputType.number,
              inputFormatters: inputFormatters,
              validator: FormValidators.compose([
                NumberValidator(allowDecimal: false),
              ]),
              maxLength: null,
            ),
          ],
          gapH8,
          PrimaryButton(
            text: unchanged ? l.continueAction : l.paymentGenerateInstallments,
            onPressed: busy ? null : submit,
          ),
          // if (accepted && !unchanged)
          //   PrimaryTextButton(text: l.discardChanges, onPressed: resume),
        ],
      ),
    );
  }
}
