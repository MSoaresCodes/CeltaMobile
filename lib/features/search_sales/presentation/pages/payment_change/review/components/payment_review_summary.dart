part of '../payment_review_page.dart';

class _PaymentReviewSummary extends StatelessWidget {
  final String title;
  final List<PaymentChangeGroupEntity>? originalGroups;
  final PaymentReview review;
  final Set<PaymentChangeRepresentation> outdated;

  const _PaymentReviewSummary({
    required this.title,
    this.originalGroups,
    required this.review,
    this.outdated = const {},
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sale = review.context;
    final draft = review.draft;
    final link = sale.covenants
        .where((c) => c.id == sale.covenantId)
        .firstOrNull;
    final originals = {
      for (final group in originalGroups ?? <PaymentChangeGroupEntity>[])
        group.representation: group,
    };
    String method(int id) => review.methods[id]?.description ?? id.toString();
    Widget adjustment(String title, PaymentChangeAdjustmentEntity? value) =>
        value?.type == PaymentChangeAdjustmentType.percentage
        ? TitleAndSubTitle(
            title: title,
            subTitle: '${value!.value.formatHundredths()}%',
          )
        : PaymentMoney(title, value?.value ?? 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Sizes.p12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseText.titleMedium(title),
            gapH8,
            TitleAndSubTitle(title: l.customer, subTitle: sale.customer?.name),
            if (sale.covenantId != null) ...[
              TitleAndSubTitle(
                title: l.paymentCovenant,
                subTitle: link?.name ?? sale.covenantId.toString(),
              ),
              PaymentMoney(l.paymentCovenantTotal, review.covenantCents),
            ],
            if ((draft.discount?.value ?? 0) != 0)
              adjustment(l.discount, draft.discount),
            if ((draft.surcharge?.value ?? 0) != 0)
              adjustment(l.surcharge, draft.surcharge),
            for (final group in draft.groups) ...[
              const Divider(),
              if (draft.groups.length > 1)
                BaseText.titleMedium(
                  group.representation == PaymentChangeRepresentation.fiscal
                      ? l.paymentWithoutRepresentation
                      : l.paymentWithRepresentation,
                ),
              PaymentMoney(
                l.paymentNetDue,
                outdated.contains(group.representation) ? null : group.dueCents,
              ),
              // PaymentMoney(l.paymentEntered, group.enteredCents),
              for (final (index, row) in group.portions.indexed) ...[
                if (index > 0) const Divider(),
                gapH8,
                RichText(
                  text: TextSpan(
                    children: [
                      WidgetSpan(
                        child: PaymentMoney(
                          row.dueDate.formatDate(),
                          row.amountCents,
                        ),
                      ),
                      if (originals[group.representation] case final original?)
                        if (PaymentReview.methodChanged(original, group, index))
                          WidgetSpan(
                            child: BaseText(
                              '   ${l.paymentChanged}',
                              fontStyle: .italic,
                            ),
                          ),
                    ],
                  ),
                ),

                if (row.remainingCents > 0 && group.defaultMethodId != null)
                  PaymentMoney(
                    method(group.defaultMethodId!),
                    row.remainingCents,
                  ),
                for (final part in row.allocations)
                  PaymentMoney(
                    part.methodDescription ?? method(part.methodId),
                    part.amountCents,
                  ),
                if (row.financialCreditCents > 0)
                  PaymentMoney(l.paymentCredit, row.financialCreditCents),
                if (row.changeCents > 0)
                  PaymentMoney(l.paymentCashChange, row.changeCents),
              ],
              if (group.portions.isEmpty) PaymentErrorText(l.noPaymentsAdded),
            ],
          ],
        ),
      ),
    );
  }
}
