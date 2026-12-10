part of 'validity_products.dart';

class _ValidityRowFields extends ConsumerWidget {
  const _ValidityRowFields({
    required this.draftsProvider,
    required this.index,
    required this.showErrors,
    required this.onDelete,
  });

  final ValidityDraftsControllerProvider draftsProvider;
  final int index;
  final bool showErrors;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(
      draftsProvider.select((s) => s?.rows.elementAtOrNull(index)),
    );
    if (draft == null) return const SizedBox.shrink();
    return ValidityRowFields(
      key: ValueKey(draft.id),
      draft: draft,
      showErrors: showErrors,
      onChanged: ref.read(draftsProvider.notifier).updateRow,
      onDelete: onDelete,
    );
  }
}
