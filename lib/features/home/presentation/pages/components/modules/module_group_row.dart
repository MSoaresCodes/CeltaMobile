import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/home/domain/entities/entities.dart';
import 'package:celta_inventario/features/home/presentation/pages/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ModuleGroupRow extends StatelessWidget {
  const ModuleGroupRow({
    super.key,
    required this.group,
    required this.title,
    required this.favoriteModules,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final HomeModuleGroup group;
  final String title;
  final List<Modules> favoriteModules;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final modules = [
      ...favoriteModules.reversed.where(group.modules.contains),
      ...group.modules.where((module) => !favoriteModules.contains(module)),
    ];

    if (ButtonsByModuleItems.pinValidity && group == HomeModuleGroup.stock) {
      modules.remove(Modules.validity);
      modules.insert(0, Modules.validity);
    }
    if (ButtonsByModuleItems.pinSearchSales &&
        group == HomeModuleGroup.inquiries) {
      modules.remove(Modules.searchSales);
      modules.insert(0, Modules.searchSales);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Sizes.p8),
          child: Row(
            children: [
              Expanded(
                child: Semantics(header: true, child: BaseText.title(title)),
              ),
              gapW12,
              PrimaryIconButton(
                tooltip: isFavorite
                    ? context.l10n.homeUnfavoriteGroup(title)
                    : context.l10n.homeFavoriteGroup(title),
                onPressed: onToggleFavorite,
                icon: PlatformIcon(
                  materialIcon: isFavorite ? Icons.star : Icons.star_border,
                  cupertinoIcon: isFavorite
                      ? CupertinoIcons.star_fill
                      : CupertinoIcons.star,
                  size: Sizes.p20,
                  color: isFavorite
                      ? context.theme.colorScheme.primary
                      : context.theme.colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          key: PageStorageKey(group),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Sizes.p8),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final module in modules)
                  RepaintBoundary(
                    key: ValueKey(module),
                    child: ButtonsByModuleItems.buttonByModule[module]!,
                  ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(Sizes.p8, Sizes.p8, Sizes.p8, 0),
          child: Divider(height: 1),
        ),
      ],
    );
  }
}
