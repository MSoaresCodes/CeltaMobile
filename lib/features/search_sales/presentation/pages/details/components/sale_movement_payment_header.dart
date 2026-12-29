import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/details/components/components.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SaleMovementPaymentHeader extends ConsumerWidget {
  final int count;
  final SaleMovementQuery? query;

  const SaleMovementPaymentHeader({
    super.key,
    required this.count,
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

    Future<void> open({bool capture = false}) async {
      if (query == null) return;
      final releaseImage = capture
          ? ref.read(receiptCaptureControllerProvider.notifier).releaseImage
          : null;
      PaymentReceiptInput? receipt;
      try {
        if (capture) {
          receipt = await showModalPage<PaymentReceiptInput>(
            ReceiptCapture(query),
            context,
          );
          if (receipt == null || !context.mounted) return;
        }
        await context.pushNamed<void>(
          Routes.searchSalesPaymentChange.name,
          pathParameters: {
            'enterpriseCode': query.enterpriseId.toString(),
            'movementId': query.movementId.toString(),
          },
          queryParameters: {
            'day': query.billingDay.toIso8601String(),
            'document': query.documentNumber!,
          },
          extra: receipt == null ? null : {'receipt': receipt},
        );
      } finally {
        if (receipt != null && releaseImage != null) {
          await releaseImage(receipt.imagePath);
        }
      }
    }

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
              text: context.l10n.changePaymentsManually,
              isSmall: true,
              onPressed: () => open(),
            ),
            if (PlatformUtil.isMobile)
              PrimaryTextButton(
                text: context.l10n.receiptScan,
                platformIcon: const PlatformIcon(
                  cupertinoIcon: CupertinoIcons.sparkles,
                  materialIcon: CupertinoIcons.sparkles,
                ),
                isSmall: true,
                onPressed: () => open(capture: true),
              ),
          ],
        ],
      ),
    );
  }
}
