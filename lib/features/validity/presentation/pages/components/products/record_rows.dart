part of './validity_products.dart';

class _RecordRows extends ConsumerWidget {
  const _RecordRows({
    super.key,
    required this.item,
    required this.index,
    required this.totalItemsLength,
  });
  final BSFValidityRecordEntity item;
  final int index;
  final int totalItemsLength;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canUpdate = ref.watch(
      canAccessResourceStateControllerProvider(.generic, .validityUpdate),
    );
    final canDelete = ref.watch(
      canAccessResourceStateControllerProvider(.generic, .validityUpdate),
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  TitleAndSubTitle(
                    title: context.l10n.expiration,
                    subTitle: item.validityDate.formatDate(),
                  ),
                  TitleAndSubTitle(
                    title: context.l10n.quantity,
                    subTitle: item.quantity.toString().toBrazilianNumber(),
                  ),
                  if (item.observations?.isNotEmpty ?? false)
                    TitleAndSubTitle(
                      title: context.l10n.notes,
                      subTitle: item.observations,
                    ),
                ],
              ),
            ),
            Consumer(
              builder: (_, ref, _) {
                return Column(
                  children: [
                    if (canUpdate.value == true)
                      IconButton(
                        onPressed: () {
                          //TODO allow updating
                        },
                        icon: const PlatformIcon(
                          cupertinoIcon: CupertinoIcons.pencil,
                          materialIcon: Icons.edit,
                        ),
                      ),
                    if (canDelete.value == true)
                      IconButton(
                        onPressed: () {
                          //TODO allow updating
                        },
                        icon: const PlatformIcon(
                          cupertinoIcon: CupertinoIcons.delete,
                          materialIcon: Icons.delete,
                          color: Colors.red,
                        ),
                      ),
                  ],
                );
              },
            ), //TODO create PrimaryButton.icon
          ],
        ),
        if (index + 1 < totalItemsLength) const Divider(),
        if (canDelete.value == true &&
            totalItemsLength > 1 &&
            index == totalItemsLength - 1) ...[
          const Divider(),
          PrimaryTextButton(
            text: context.l10n.deleteAllProductRecords,
            color: Colors.red,
            onPressed: () {
              //TODO delete all rows
            },
            platformIcon: const PlatformIcon(
              cupertinoIcon: CupertinoIcons.delete,
              materialIcon: Icons.delete,
            ),
          ),
        ],
      ],
    );
  }
}
