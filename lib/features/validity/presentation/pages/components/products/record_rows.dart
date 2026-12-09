part of 'validity_products.dart';

class _RecordRows extends StatelessWidget {
  const _RecordRows({required this.date, required this.quantity, this.notes});

  final DateTime? date;
  final double quantity;
  final String? notes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        TitleAndSubTitle(
          title: context.l10n.expiration,
          subTitle: date?.formatDate(),
        ),
        TitleAndSubTitle(
          title: context.l10n.quantity,
          subTitle: quantity.toString().toBrl(3, true),
        ),
        if (notes?.isNotEmpty ?? false)
          TitleAndSubTitle(title: context.l10n.notes, subTitle: notes),
        const Divider(),
      ],
    );
  }
}
