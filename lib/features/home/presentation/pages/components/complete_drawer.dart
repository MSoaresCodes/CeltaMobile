import 'dart:math';

import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/app_version/app_version.dart';
import 'package:celta_inventario/core/presentation/controllers/url_launch/url_launch.dart';
import 'package:celta_inventario/features/home/presentation/pages/components/components.dart';
import 'package:celta_inventario/localization/presentation/components/components.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CompleteDrawer extends ConsumerWidget {
  const CompleteDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaSize = MediaQuery.sizeOf(context);

    return Drawer(
      width: min(mediaSize.width * 0.85, 400),
      child: SafeArea(
        child: Column(
          children: [
            const Flexible(child: CeltaImage()),
            const Expanded(
              flex: 3,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserNameDrawerItem(),
                    gapH16,
                    Padding(
                      padding: .symmetric(horizontal: Sizes.p8),
                      child: LanguageSelector(),
                    ),
                    _StoreReviewLink(),
                  ],
                ),
              ),
            ),
            const ExitDrawerItem(),
            Consumer(
              builder: (context, ref, child) {
                return AsyncValueWidget(
                  value: ref.watch(appVersionStateControllerProvider),
                  tryAgain: () =>
                      ref.invalidate(appVersionStateControllerProvider),
                  data: (version) {
                    return Text(context.l10n.appVersion(version));
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreReviewLink extends ConsumerWidget {
  const _StoreReviewLink();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!PlatformUtil.isMobile) {
      return const SizedBox.shrink();
    }
    final url = PlatformUtil.isAndroid
        ? 'https://play.google.com/store/apps/details?id=br.com.celtaware.inventario'
        : 'https://apps.apple.com/app/id6504156890?action=write-review';
    ref.listen(urlLaunchControllerProvider, (_, next) {
      next.showAlertDialogOnError(context);
    });
    return PrimaryTextButton(
      text: context.l10n.appFeedbackStore,
      platformIcon: const PlatformIcon(
        cupertinoIcon: Icons.apple,
        materialIcon: Icons.android,
      ),
      iconAlignment: IconAlignment.start,
      onPressed: () =>
          ref.read(urlLaunchControllerProvider.notifier).launch(url),
    );
  }
}
