part of 'validity_products.dart';

class _ProductTitle extends StatelessWidget {
  const _ProductTitle({
    required this.firstRecord,
    required this.totalQuantities,
  });
  final BSFValidityRecordEntity firstRecord;
  final double totalQuantities;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      runSpacing: Sizes.p8,
      spacing: Sizes.p8,
      alignment: WrapAlignment.spaceBetween,
      children: [
        BaseRichText(
          texts: [
            BaseText.title(
              "${firstRecord.productPackingCode} ", //TODO show PLU instead
              color: context.theme.secondaryHeaderColor,
            ),
            BaseText.title(firstRecord.product.name),
            BaseText.title(
              ' (${firstRecord.product.packingDescription.toString()})',
              color: context.theme.colorScheme.secondary,
            ),
          ],
        ),
        BaseText.title(
          "${totalQuantities.toString().toBrazilianNumber() /* TODO change to BRL */} ${context.l10n.quantityShort.toLowerCase()}",
          color: context.theme.primaryColor,
        ),
      ],
    );
  }
}
