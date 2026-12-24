part of '../payment_financial_page.dart';

class _PaymentReviewAction extends HookConsumerWidget {
  const _PaymentReviewAction();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final draft = ref.watch(paymentChangeDraftControllerProvider)!;
    final preview = ref.watch(paymentChangePreviewControllerProvider);
    ref.watch(paymentChangeContextControllerProvider);
    ref.watch(paymentChangeSaveControllerProvider);
    ref.watch(paymentChangeEditorControllerProvider);
    final editor = ref.read(paymentChangeEditorControllerProvider.notifier);
    final ready = editor.canReview;
    final error = preview.error;
    useEffect(() {
      if (error != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) Scrollable.ensureVisible(context, alignment: 1);
        });
      }
      return null;
    }, [error]);

    final blocked = draft.draft.groups.indexWhere(
      (group) =>
          !draft.generatedGroups.contains(group.representation) ||
          draft.groupsNeedingRecalculation.contains(group.representation) ||
          !group.fullyPaid,
    );
    final otherGroup = blocked >= 0 && blocked != draft.activePosition!.code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null)
          PaymentErrorText(l.paymentFeedback(error))
        else if (otherGroup)
          PaymentErrorText(l.paymentInvalidGroups)
        else if (!draft.totalsMatch &&
            draft.activeGroup!.paymentBalanceCents == 0)
          PaymentErrorText(l.paymentCheckTotals),
        PrimaryButton(
          text: error == null ? l.paymentReview : l.tryAgain,
          isLoading: preview.isLoading,
          onPressed: ready ? editor.prepareReview : null,
        ),
      ],
    );
  }
}
