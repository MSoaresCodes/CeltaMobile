part of '../payment_financial_page.dart';

class _PaymentScheduleFields extends HookConsumerWidget {
  const _PaymentScheduleFields();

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
    final count = useTextEditingController(
      text: group.portions.isEmpty ? '1' : group.portions.length.toString(),
    );
    final enteredCount = int.tryParse(useValueListenable(count).text);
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
    );
    final balance = group.paymentBalanceCents;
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
      final installmentCount = int.parse(count.text);
      final schedule = PaymentChangeReplacementScheduleEntity(
        count: installmentCount,
        firstDueDate: firstDueDate.value,
        intervalDays: installmentCount > 1 ? int.parse(interval.text) : null,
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

    if (state.canAllocate) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaymentMoney(l.paymentNetDue, group.dueCents),
          PaymentMoney(l.paymentEntered, group.paidCents),
          if (balance != 0)
            PaymentErrorText(
              balance > 0 ? l.paymentRemaining : l.paymentExcess,
              cents: balance.abs(),
            ),
          PrimaryTextButton(
            text: l.paymentGenerateInstallments,
            onPressed: edits.editScheduleInputs,
          ),
        ],
      );
    }
    if (busy) return const LoadingWidget();
    if (state.groupsNeedingRecalculation.isNotEmpty) {
      return PrimaryButton(
        text: l.tryAgain,
        onPressed: ref.read(editorProvider.notifier).recalculate,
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
          BaseTextFormField(
            controller: count,
            labelText: l.paymentInstallmentCount,
            keyboardType: TextInputType.number,
            inputFormatters: inputFormatters,
            validator: FormValidators.compose([
              NumberValidator(allowDecimal: false),
            ]),
            maxLength: null,
          ),
          gapH8,
          OutlinedButton(
            onPressed: selectFirstDueDate,
            child: BaseText(
              [
                l.paymentFirstDueDate,
                firstDueDate.value.formatDate(),
              ].join(' '),
            ),
          ),
          if (showInterval) ...[
            gapH8,
            BaseTextFormField(
              controller: interval,
              labelText: l.paymentIntervalDays,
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
            onPressed: unchanged ? resume : generate,
          ),
          if (accepted && !unchanged)
            PrimaryTextButton(text: l.discardChanges, onPressed: resume),
        ],
      ),
    );
  }
}

// ignore: unused_element
class _AdjustmentButton extends ConsumerWidget {
  const _AdjustmentButton({
    required this.label,
    required this.entry,
    // ignore: unused_element_parameter
    this.discount = false,
  });
  final String label;
  final PaymentChangeAdjustmentEntity? entry;
  final bool discount;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = entry?.type == PaymentChangeAdjustmentType.percentage;
    final amount = (entry?.value ?? 0).formatHundredths();
    return PrimaryTextButton(
      text: (entry?.value ?? 0) == 0
          ? '+ $label'
          : '$label  $amount${percent ? '%' : ''}',
      onPressed: () async {
        final result = await showModalPage<PaymentChangeAdjustmentEntity>(
          _PaymentAdjustmentEditor(title: label, initial: entry),
          context,
        );
        if (!context.mounted || result == null) return;
        final editor = ref.read(paymentChangeEditorControllerProvider.notifier);
        editor.updateDiscountOrSurcharge(result, discount: discount);
        await editor.recalculate();
      },
    );
  }
}
