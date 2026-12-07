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

    final draftRows = useState<List<ValidityRowDraft>?>(null);
    final drafts = draftRows.value;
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
      draftRows.value = null;
      showErrors.value = false;
    }

    Future<void> save() async {
      if (drafts == null || ref.read(actionsProvider).isLoading) return;
      final changed = drafts.where((draft) => draft.isChanged).toList();
      final today = brasiliaToday();
      if (formKey.currentState?.validate() != true ||
          changed.any((draft) => !draft.hasValidDate(today))) {
        showErrors.value = true;
        return;
      }
      if (formKey.currentState?.validate() != true) return;
      if (changed.isEmpty) {
        closeEditor();
        return;
      }

      final updates = <BSFValidityUpdateRowEntity>[];
      final inserts = <BSFValidityInsertRowEntity>[];
      for (final draft in changed) {
        final original = draft.original;
        if (original == null) {
          inserts.add(
            BSFValidityInsertRowEntity(
              productCode: firstRecord.productCode,
              productPackingCode: firstRecord.productPackingCode,
              validityDate: draft.date!,
              quantity: draft.quantity!,
              observations: draft.notes,
            ),
          );
        } else {
          updates.add(
            BSFValidityUpdateRowEntity(
              code: original.code,
              validityDate: draft.date!,
              quantity: draft.quantity!,
              observations: draft.notes,
            ),
          );
        }
      }
      if ((updates.isNotEmpty && !canUpdate) ||
          (inserts.isNotEmpty && !canInsert)) {
        return;
      }

      FocusScope.of(context).unfocus();
      await ref
          .read(actionsProvider.notifier)
          .saveProductRows(updates: updates, inserts: inserts);
      if (context.mounted && ref.read(actionsProvider).hasValue) closeEditor();
    }

    const padding = EdgeInsets.fromLTRB(Sizes.p8, 0, Sizes.p8, Sizes.p8);
    return ExpansionTile(
      maintainState: drafts != null,
      childrenPadding: padding,
      tilePadding: padding,
      title: _ProductTitle(
        firstRecord: firstRecord,
        totalQuantities: records.fold(0.0, (p, e) => p + e.quantity),
      ),
      subtitle: BaseText(firstRecord.observations ?? ''),
      children: [
        if (drafts == null) ...[
          if (canUpdate)
            Align(
              alignment: .centerRight,
              child: PrimaryTextButton(
                onPressed: () => draftRows.value = records
                    .map(ValidityRowDraft.new)
                    .toList(),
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
                for (final (index, draft) in drafts.indexed) ...[
                  if (index > 0) const Divider(),
                  // Keep field scroll offsets separate from the tile's expanded state.
                  PageStorage(
                    key: ObjectKey(draft),
                    bucket: draftStorageBucket,
                    child: _ValidityRowFields(
                      key: ValueKey(draft),
                      draft: draft,
                      showErrors: showErrors.value,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(),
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
                  onPressed: () =>
                      draftRows.value = [...drafts, ValidityRowDraft(null)],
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
