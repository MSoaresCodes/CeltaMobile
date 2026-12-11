import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/resource/resource.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/localization/generated/generated.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../mocks/mocks.dart';

class _FinishOfferController extends FinishOfferController {
  int? endedTable;

  @override
  Future<void> finish({
    required ProductEntity product,
    required int priceTypeCode,
    required DateTime now,
  }) async {
    endedTable = priceTypeCode;
  }
}

void main() {
  for (final canAccess in [true, false]) {
    testWidgets(
      'shows packing tables and applies offer permissions per row (access: $canAccess)',
      (tester) async {
        final product = EntityFactory.makeProductEntity().copyWith(
          EnterpriseCode: 42,
          priceTypes: [
            EntityFactory.makeBSFProductPriceTypeEntity(
              code: 1,
              salePrice: 31,
              offerPrice: 29,
              allowsOffer: true,
            ),
            EntityFactory.makeBSFProductPriceTypeEntity(
              code: 2,
              salePrice: 32,
              offerPrice: 28,
              allowsOffer: true,
              allowedToUser: false,
            ),
            EntityFactory.makeBSFProductPriceTypeEntity(
              code: 3,
              salePrice: 33,
              offerPrice: 27,
            ),
            EntityFactory.makeBSFProductPriceTypeEntity(
              code: 1017,
              salePrice: 34.21,
              offerPrice: 26.54,
              allowsOffer: true,
            ),
          ],
        );
        final permission = canAccessResourceStateControllerProvider(
          BsRoutine.adjustSalePrice,
          BsResource.adjustSalePrice,
        );
        final finishOffer = _FinishOfferController();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              permission.overrideWithBuild((_, _) => canAccess),
              finishOfferControllerProvider(
                product.ProductPackingCode!,
                product.EnterpriseCode,
              ).overrideWith(() => finishOffer),
            ],
            child: MaterialApp(
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Prices(
                    widget: ProductInfoModal(
                      product: product,
                      routine: BsRoutine.adjustSalePrice,
                      showPrices: true,
                      showStocks: false,
                      showAddresses: false,
                      showShoppings: false,
                      showCosts: false,
                      showMargins: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final custom = find.ancestor(
          of: find.textContaining('Table 1017', findRichText: true),
          matching: find.byType(Card),
        );
        expect(
          find.descendant(
            of: custom,
            matching: find.textContaining('34,21', findRichText: true),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: custom,
            matching: find.textContaining('26,54', findRichText: true),
          ),
          findsOneWidget,
        );

        final endOffer = find.text(
          AppLocalizations.of(tester.element(custom)).endOfferAction,
        );
        if (canAccess) {
          final retail = find.ancestor(
            of: find.textContaining(RegExp(r'Table 1\b'), findRichText: true),
            matching: find.byType(Card),
          );
          expect(
            find.descendant(of: retail, matching: endOffer),
            findsOneWidget,
          );
          expect(endOffer, findsNWidgets(2));
          final customAction = find.descendant(of: custom, matching: endOffer);
          await tester.ensureVisible(customAction);
          await tester.tap(customAction);
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(tester.element(custom));
          expect(find.text(l10n.endNamedOffer('Table 1017')), findsOneWidget);
          await tester.tap(find.text(l10n.yes));
          await tester.pumpAndSettle();
          expect(finishOffer.endedTable, 1017);
        } else {
          expect(endOffer, findsNothing);
        }
      },
    );
  }
}
