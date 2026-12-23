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
    final editor = paymentChangeEditorControllerProvider;
    final generating = ref.watch(editor.select((s) => s.isLoading));
    final form = useMemoized(GlobalKey<FormState>.new);
    final count = useTextEditingController(
      text: group.portions.isEmpty ? '1' : group.portions.length.toString(),
    );
    final showInterval = useListenableSelector(
      count,
      () => (int.tryParse(count.text) ?? 0) > 1,
    );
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
      final initialGroup = state.initialDraft.groups[state.activeGroupIndex!];
      final session = ref.read(paymentChangeContextControllerProvider);
      if (!listEquals(group.portions, initialGroup.portions) ||
          group.defaultMethodId != initialGroup.defaultMethodId) {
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
      await ref.read(editor.notifier).generateInstallments(schedule);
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
          PaymentMoney(l.paymentEntered, group.paidCents),
          if (group.portions.length == 1 && atSightId == group.conditionId)
            TitleAndSubTitle(
              title: l.paymentTerms,
              subTitle: l.immediatePayment,
            ),
          if (state.activeDueCents != null && balance != 0)
            PaymentErrorText(
              balance > 0 ? l.paymentRemaining : l.paymentExcess,
              cents: balance.abs(),
            ),
          BaseTextFormField(
            controller: count,
            enabled: !generating,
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
            onPressed: generating ? null : selectFirstDueDate,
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
              enabled: !generating,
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
            text: l.paymentGenerateInstallments,
            onPressed: generating ? null : generate,
          ),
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
      onPressed: ref.watch(paymentChangeEditorControllerProvider).isLoading
          ? null
          : () async {
              final result = await showModalPage<PaymentChangeAdjustmentEntity>(
                _PaymentAdjustmentEditor(title: label, initial: entry),
                context,
              );
              if (!context.mounted || result == null) return;
              final editor = ref.read(
                paymentChangeEditorControllerProvider.notifier,
              );
              editor.updateDiscountOrSurcharge(result, discount: discount);
              await editor.recalculate();
            },
    );
  }
}
