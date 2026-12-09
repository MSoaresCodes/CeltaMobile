part of 'validity_products.dart';

class ValidityProductTile extends HookConsumerWidget {
  const ValidityProductTile.recorded({
    super.key,
    required this.enterpriseCode,
    required List<BSFValidityRecordEntity> this.records,
  }) : stagedRows = null;

  const ValidityProductTile.staged({
    super.key,
    required this.enterpriseCode,
    required List<ValidityStagedRow> rows,
  }) : stagedRows = rows,
       records = null;

  final int enterpriseCode;
  final List<BSFValidityRecordEntity>? records;
  final List<ValidityStagedRow>? stagedRows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firstRecord = records?.first;
    final staged = stagedRows;
    final product = staged?.first.product;
    final packing =
        (product?.PackingAbbreviation?.trim() ?? product?.PackingQuantity ?? '')
            .formattedPacking() ??
        '';
    final productCode = firstRecord?.productCode ?? product!.ProductCode!;
    final packingCode =
        firstRecord?.productPackingCode ??
        (packing.isEmpty ? product?.ProductPackingCode ?? 0 : 0);
    bool checkPermission(BsResource resource) {
      return ref
              .watch(
                canAccessResourceStateControllerProvider(.generic, resource),
              )
              .value ==
          true;
    }

    final canUpdate = staged != null || checkPermission(.validityUpdate);
    final canInsert = staged != null || checkPermission(.validityInsert);
    final canDelete = staged != null || checkPermission(.validityDelete);
    final bool canUpdateInsertOrDelete = canUpdate || canInsert || canDelete;

    final actionsProvider = validityActionsControllerProvider(enterpriseCode);
    final draftsProvider = validityDraftsControllerProvider(
      enterpriseCode,
      productCode,
      packingCode,
      staged == null ? null : packing,
    );
    final draftsController = ref.read(draftsProvider.notifier);
    final drafts = ref.watch(draftsProvider.select((s) => s?.rows));
    // Isolate field scroll offsets from the tile's saved expansion state.
    final draftStorageBucket = useMemoized(PageStorageBucket.new);
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final showErrors = useState(false);
    final isEditing = drafts != null;

    useEffect(() {
      if (!isEditing) return null;
      KeepAliveHandle? handle;
      var active = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!active || !context.mounted) return;
        final keepAlive = KeepAliveHandle();
        handle = keepAlive;
        KeepAliveNotification(keepAlive).dispatch(context);
      });
      return () {
        active = false;
        handle?.dispose();
      };
    }, [isEditing]);
    final l10n = context.l10n;

    void closeEditor() {
      draftsController.close();
      showErrors.value = false;
    }

    bool allFieldsAreValid() =>
        formKey.currentState?.validate() == true &&
        !draftsController.hasInvalidDates(brasiliaToday());

    Future<void> save() async {
      if (drafts == null ||
          (staged == null && ref.read(actionsProvider).isLoading)) {
        return;
      }
      if (!allFieldsAreValid()) {
        showErrors.value = true;
        return;
      }
      FocusScope.of(context).unfocus();
      if (staged != null) {
        final (saved, error) = ref
            .read(
              validityAddProductsDraftsControllerProvider(
                enterpriseCode,
              ).notifier,
            )
            .updateDraftRows(staged, drafts);
        if (saved) {
          closeEditor();
        } else if (error != null && error.isNotEmpty) {
          await showAlertDialog(
            context: context,
            title: l10n.error,
            content: error,
          );
        }
        return;
      }
      final saved = await ref
          .read(actionsProvider.notifier)
          .saveProductRows(
            productCode: productCode,
            productPackingCode: packingCode,
          );
      if (context.mounted && saved) closeEditor();
    }

    const padding = EdgeInsets.fromLTRB(Sizes.p8, 0, Sizes.p8, Sizes.p8);
    final observation =
        (firstRecord?.observations ?? staged?.first.draft.notes ?? '').trim();

    final totalQuantities = staged != null
        ? staged.fold<double>(0, (p, e) => p + (e.draft.quantity ?? 0))
        : records!.fold<double>(0, (sum, row) => sum + row.quantity);
    return Padding(
      padding: const EdgeInsets.only(bottom: Sizes.p8),
      child: ExpansionTile(
        maintainState: isEditing,
        childrenPadding: padding,
        tilePadding: padding.copyWith(bottom: 0),
        title: ValidityProductTitle(
          plu: firstRecord?.plu ?? product?.PLU ?? '',
          name: firstRecord?.product.name ?? product?.Name ?? '',
          packing: firstRecord?.product.packingDescription ?? packing,
        ),
        subtitle: Column(
          crossAxisAlignment: .start,
          children: [
            if (totalQuantities > 0)
              TitleAndSubTitle(
                title: context.l10n.quantity,
                subTitle: totalQuantities.toString().toBrl(3, true),
                subTitleStyle: TextStyle(
                  color: context.theme.primaryColor,
                  fontWeight: .bold,
                ),
              ),
            if (observation.isNotEmpty)
              BaseText(observation, fontStyle: .italic),
          ],
        ),
        children: [
          if (drafts == null) ...[
            for (final record in records ?? const <BSFValidityRecordEntity>[])
              _RecordRows(
                date: record.validityDate,
                quantity: record.quantity,
                notes: record.observations,
              ),
            if (staged != null)
              for (final row in staged)
                _RecordRows(
                  date: row.draft.date,
                  quantity: row.draft.quantity ?? 0,
                  notes: row.draft.notes,
                ),
            if (canUpdateInsertOrDelete)
              PrimaryTextButton(
                onPressed: () {
                  if (staged == null) {
                    draftsController.open(records!);
                  } else {
                    draftsController.openDrafts(staged.map((row) => row.draft));
                  }
                },
                text: l10n.change,
                platformIcon: const PlatformIcon(
                  cupertinoIcon: CupertinoIcons.pencil,
                  materialIcon: Icons.edit,
                ),
              ),
          ] else ...[
            Form(
              key: formKey,
              child: Column(
                children: [
                  for (final (index, draft) in drafts.indexed) ...[
                    if (index > 0) const Divider(),
                    PageStorage(
                      key: ValueKey(draft.id),
                      bucket: draftStorageBucket,
                      child: Column(
                        crossAxisAlignment: .stretch,
                        children: [
                          if (draft.original == null ? canInsert : canUpdate)
                            _ValidityRowFields(
                              draftsProvider: draftsProvider,
                              index: index,
                              showErrors: showErrors.value,
                            )
                          else if (draft.original case final record?)
                            _RecordRows(
                              date: record.validityDate,
                              quantity: record.quantity,
                              notes: record.observations,
                            ),
                          if (draft.original == null || canDelete)
                            Align(
                              alignment: .topRight,
                              child: IconButton(
                                tooltip: l10n.remove,
                                onPressed: () => ref
                                    .read(draftsProvider.notifier)
                                    .removeRow(index),
                                icon: PlatformIcon(
                                  cupertinoIcon: CupertinoIcons.delete,
                                  materialIcon: Icons.delete,
                                  color: context.theme.colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(),
            if (showErrors.value && drafts.length > 4)
              BaseText.error(l10n.validityRowContainsError),
            Wrap(
              spacing: Sizes.p8,
              runSpacing: Sizes.p8,
              alignment: .spaceEvenly,
              children: [
                PrimaryTextButton(
                  onPressed: closeEditor,
                  text: l10n.cancel,
                  color: Colors.red,
                ),
                // if (canDelete &&
                //     drafts.length > 1 &&
                //     (staged != null ||
                //         drafts.any((draft) => draft.original != null)))
                //   PrimaryTextButton(
                //     text: l10n.deleteAllProductRecords,
                //     color: context.theme.colorScheme.error,
                //     onPressed: draftsController.removeAllRows,
                //   ),
                if (canInsert)
                  PrimaryTextButton(
                    text: l10n.add,
                    onPressed: () {
                      if (!allFieldsAreValid()) {
                        showErrors.value = true;
                        return;
                      }
                      draftsController.addRow();
                    },
                    platformIcon: const PlatformIcon(
                      cupertinoIcon: CupertinoIcons.add,
                      materialIcon: Icons.add,
                    ),
                  ),
                PrimaryTextButton(
                  text: l10n.save,
                  onPressed: save,
                  platformIcon: const PlatformIcon(
                    cupertinoIcon: CupertinoIcons.checkmark,
                    materialIcon: Icons.check,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
