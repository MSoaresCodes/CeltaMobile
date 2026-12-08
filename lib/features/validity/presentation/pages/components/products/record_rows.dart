part of 'validity_products.dart';

class _RecordRows extends StatelessWidget {
  const _RecordRows({required this.item});

  final BSFValidityRecordEntity item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        TitleAndSubTitle(
          title: context.l10n.expiration,
          subTitle: item.validityDate.formatDate(),
        ),
        TitleAndSubTitle(
          title: context.l10n.quantity,
          subTitle: item.quantity.toString().toBrl(3, true),
        ),
        if (item.observations?.isNotEmpty ?? false)
          TitleAndSubTitle(
            title: context.l10n.notes,
            subTitle: item.observations,
          ),
        const Divider(),
      ],
    );
  }
}
