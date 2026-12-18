import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/constants/constants.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
    // Keep production read-only until payment reconciliation passes.
    final query = this.query;
    final allowed =
        kDebugMode &&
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
          if (allowed)
            PrimaryTextButton(
              text: context.l10n.changePayments,
              isSmall: true,
              onPressed: () => context.pushNamed(
                Routes.searchSalesPaymentChange.name,
                pathParameters: {
                  'enterpriseCode': query.enterpriseId.toString(),
                  'movementId': query.movementId.toString(),
                },
                queryParameters: {
                  'day': query.billingDay.toIso8601String(),
                  'document': query.documentNumber!,
                },
              ),
            ),
        ],
      ),
    );
  }
}
