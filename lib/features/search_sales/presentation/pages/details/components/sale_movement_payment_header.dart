import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SaleMovementPaymentHeader extends ConsumerWidget {
  final int count;
  final Future<void> Function({required bool capture}) onOpen;
  final SaleMovementQuery? query;

  const SaleMovementPaymentHeader({
    super.key,
    required this.count,
    required this.onOpen,
    required this.query,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = this.query;
    final allowed =
        query != null &&
        ref.watch(
          canAccessResourceStateControllerProvider(
            .generic,
            .changePayments,
          ).select((s) => s.asData?.value == true),
        );
    if (!allowed && count == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: Sizes.p12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Sizes.p8,
        children: [
          BaseText.titleMedium(context.l10n.payments(count)),
          if (allowed) ...[
            PrimaryTextButton(
              text: context.l10n.changePayments,
              isSmall: true,
              onPressed: () => onOpen(capture: false),
            ),
            if (PlatformUtil.isMobile)
              PrimaryTextButton(
                text: context.l10n.receiptScan,
                platformIcon: const PlatformIcon(
                  cupertinoIcon: CupertinoIcons.sparkles,
                  materialIcon: CupertinoIcons.sparkles,
                ),
                isSmall: true,
                onPressed: () => onOpen(capture: true),
              ),
          ],
        ],
      ),
    );
  }
}
