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

    final actionsProvider = validityActionsControllerProvider(
      firstRecord.enterpriseCode,
    );

    final draftsProvider = validityDraftsControllerProvider(
      firstRecord.enterpriseCode,
      firstRecord.productCode,
      firstRecord.productPackingCode,
    );
    final draftCount = ref.watch(draftsProvider.select((rows) => rows?.length));
    // Isolate field scroll offsets from the tile's saved expansion state.
    final draftStorageBucket = useMemoized(PageStorageBucket.new);
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final showErrors = useState(false);
    final isEditing = draftCount != null;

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
      tilePadding: padding,
      title: _ProductTitle(
        firstRecord: firstRecord,
        totalQuantities: records.fold(0.0, (p, e) => p + e.quantity),
      ),
      subtitle: firstRecord.observations?.isNotEmpty ?? false
          ? BaseText(firstRecord.observations ?? '')
          : null,
      children: [
        if (draftCount == null) ...[
          if (canUpdate)
            Align(
              alignment: .centerRight,
              child: PrimaryTextButton(
                onPressed: () =>
                    ref.read(draftsProvider.notifier).open(records),
                text: l10n.change,
                platformIcon: const PlatformIcon(
                  cupertinoIcon: CupertinoIcons.pencil,
                  materialIcon: Icons.edit,
                ),
              ),
            ),
          for (final (index, record) in records.indexed)
            _RecordRows(
              key: ValueKey(record.code),
              item: record,
              index: index,
              totalItemsLength: records.length,
            ),
        ] else ...[
          Form(
            key: formKey,
            child: Column(
              children: [
                for (var index = 0; index < draftCount; index++) ...[
                  if (index > 0) const Divider(),
                  PageStorage(
                    key: ValueKey(index),
                    bucket: draftStorageBucket,
                    child: _ValidityRowFields(
                      draftsProvider: draftsProvider,
                      index: index,
                      showErrors: showErrors.value,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(),
          if (showErrors.value && draftCount > 4)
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
              //TODO improve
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
