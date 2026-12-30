import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/home/domain/entities/entities.dart';
import 'package:celta_inventario/features/home/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/home/presentation/pages/components/components.dart';
import 'package:celta_inventario/features/home/providers.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ModulesWidget extends HookConsumerWidget {
  const ModulesWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(localFavoriteModulesRepositoryProvider);
    final initialGroups = useMemoized(repository.loadFavoriteGroups, [
      repository,
    ]);
    final favorites = useState(initialGroups);
    final saving = useState(false);
    final scrollController = useScrollController();
    final favoriteModules = ref.watch(
      favoriteModulesStateControllerProvider.select(
        (state) => state.value ?? const <Modules>[],
      ),
    );
    ref.listen(tryAccessModuleControllerProvider, (_, next) {
      next.showAlertDialogOnError(context);
    });

    final pinned = favorites.value;
    final l10n = context.l10n;
    final titles = {
      HomeModuleGroup.stock: l10n.homeGroupStock,
      HomeModuleGroup.adjustments: l10n.homeGroupAdjustments,
      HomeModuleGroup.orders: l10n.orders,
      HomeModuleGroup.purchases: l10n.purchases,
      HomeModuleGroup.operations: l10n.homeGroupOperations,
      HomeModuleGroup.inquiries: l10n.homeGroupInquiries,
    };
    final groups = [
      ...pinned,
      ...HomeModuleGroup.values
          .where((group) => !pinned.contains(group))
          .sorted(
            (a, b) =>
                titles[a]!.toLowerCase().compareTo(titles[b]!.toLowerCase()),
          ),
    ];

    Future<void> toggleFavorite(HomeModuleGroup group) async {
      if (saving.value) return;
      final wasFavorite = pinned.contains(group);

      saving.value = true;
      try {
        final updated = await repository.toggleFavoriteGroup(group);
        if (!context.mounted) return;
        favorites.value = updated;
        if (!wasFavorite && scrollController.hasClients) {
          await scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      } catch (error, stackTrace) {
        if (context.mounted) {
          AsyncValue<void>.error(
            error,
            stackTrace,
          ).showAlertDialogOnError(context);
        }
      } finally {
        if (context.mounted) saving.value = false;
      }
    }

    return ListView(
      controller: scrollController,
      padding: EdgeInsets.zero,
      children: [
        const AppFeedbackCard(),
        for (final group in groups)
          ModuleGroupRow(
            key: ValueKey(group),
            group: group,
            title: titles[group]!,
            favoriteModules: favoriteModules,
            isFavorite: pinned.contains(group),
            onToggleFavorite: saving.value ? null : () => toggleFavorite(group),
          ),
      ],
    );
  }
}
