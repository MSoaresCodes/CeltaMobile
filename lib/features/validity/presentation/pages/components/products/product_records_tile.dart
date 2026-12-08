part of 'validity_products.dart';

class _ProductRecordsTile extends HookConsumerWidget {
  const _ProductRecordsTile({super.key, required this.records});

  final List<BSFValidityRecordEntity> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firstRecord = records.first;
    bool checkPermission(BsResource resource) {
      return ref
              .watch(
                canAccessResourceStateControllerProvider(.generic, resource),
              )
              .value ==
          true;
    }

    final canUpdate = checkPermission(.validityUpdate);
    final canInsert = checkPermission(.validityInsert);
    final canDelete = checkPermission(.validityDelete);
    final bool canUpdateInsertOrDelete = canUpdate || canInsert || canDelete;

    final actionsProvider = validityActionsControllerProvider(
      firstRecord.enterpriseCode,
    );

    final draftsProvider = validityDraftsControllerProvider(
      firstRecord.enterpriseCode,
      firstRecord.productCode,
      firstRecord.productPackingCode,
    );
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
      ref.read(draftsProvider.notifier).close();
      showErrors.value = false;
    }

    bool allFieldsAreValid() =>
        formKey.currentState?.validate() == true &&
        !ref.read(draftsProvider.notifier).hasInvalidDates(brasiliaToday());

    Future<void> save() async {
      if (!isEditing || ref.read(actionsProvider).isLoading) return;
      if (!allFieldsAreValid()) {
        showErrors.value = true;
        return;
      }
      FocusScope.of(context).unfocus();
      final saved = await ref
          .read(actionsProvider.notifier)
          .saveProductRows(
            productCode: firstRecord.productCode,
            productPackingCode: firstRecord.productPackingCode,
          );
      if (context.mounted && saved) closeEditor();
    }

    const padding = EdgeInsets.fromLTRB(Sizes.p8, 0, Sizes.p8, Sizes.p8);
    return ExpansionTile(
      maintainState: isEditing,
      childrenPadding: padding,
      tilePadding: padding.copyWith(bottom: 0),
      title: _ProductTitle(
        firstRecord: firstRecord,
        totalQuantities: records.fold(0.0, (p, e) => p + e.quantity),
      ),
      subtitle: firstRecord.observations?.isNotEmpty ?? false
          ? BaseText(firstRecord.observations ?? '')
          : null,
      children: [
        if (drafts == null) ...[
          for (final record in records) _RecordRows(item: record),
          if (canUpdateInsertOrDelete)
            PrimaryTextButton(
              onPressed: () => ref.read(draftsProvider.notifier).open(records),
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
                          _RecordRows(item: record),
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
              if (canDelete &&
                  drafts.length > 1 &&
                  drafts.any((draft) => draft.original != null))
                PrimaryTextButton(
                  text: l10n.deleteAllProductRecords,
                  color: context.theme.colorScheme.error,
                  onPressed: () =>
                      ref.read(draftsProvider.notifier).removeAllRows(),
                ),
              if (canInsert)
                PrimaryTextButton(
                  text: l10n.add,
                  onPressed: () {
                    if (!allFieldsAreValid()) {
                      showErrors.value = true;
                      return;
                    }
                    ref.read(draftsProvider.notifier).addRow();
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
    );
  }
}
