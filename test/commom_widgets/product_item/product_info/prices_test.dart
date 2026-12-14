import 'dart:async';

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
  final completion = Completer<void>();

  @override
  Future<void> finish({
    required ProductEntity product,
    required DateTime now,
  }) async {
    state = const AsyncLoading();
    await completion.future;
    await ref
        .read(
          selectedProductStateControllerProvider(
            enterpriseCode!,
            product.PLU!,
          ).notifier,
        )
        .updateSelectedProduct(
          product.copyWith(
            priceTypes: [
              for (final row in product.priceTypes!)
                if (row.priceTypeCode == priceTypeCode)
                  EntityFactory.makeBSFProductPriceTypeEntity(
                    code: row.priceTypeCode,
                    salePrice: row.salePrice,
                    allowsOffer: true,
                  )
                else
                  row,
            ],
          ),
        );
    state = const AsyncData(true);
  }
}

void main() {
  for (final canAccess in [true, false]) {
    testWidgets(
      'shows packing tables and applies offer permissions per row (access: $canAccess)',
      (tester) async {
        final product = EntityFactory.makeProductEntity().copyWith(
          EnterpriseCode: 42,
          LiquidCost: 10,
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
                1017,
              ).overrideWith(() => finishOffer),
            ],
            child: MaterialApp(
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Center(
                  child: InfoButton(
                    ProductItemWidget(
                      product: product,
                      routine: BsRoutine.adjustSalePrice,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final info = find.byType(InfoButton);
        await tester.tap(info);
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
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(
            tester
                .widget<PrimaryTextButton>(
                  find.descendant(
                    of: custom,
                    matching: find.byType(PrimaryTextButton),
                  ),
                )
                .isLoading,
            isTrue,
          );
          expect(
            tester
                .widget<PrimaryTextButton>(
                  find.descendant(
                    of: retail,
                    matching: find.byType(PrimaryTextButton),
                  ),
                )
                .isLoading,
            isFalse,
          );
          finishOffer.completion.complete();
          await tester.pumpAndSettle();
          expect(find.descendant(of: custom, matching: endOffer), findsNothing);
          expect(
            find.textContaining("26,54", findRichText: true),
            findsNothing,
          );
          expect(
            find.textContaining("34,21", findRichText: true),
            findsOneWidget,
          );
          expect(
            find.descendant(of: retail, matching: endOffer),
            findsOneWidget,
          );
          Navigator.of(tester.element(custom)).pop();
          await tester.pumpAndSettle();
          expect(custom, findsNothing);
          await tester.tap(info);
          await tester.pumpAndSettle();
          expect(custom, findsOneWidget);
          expect(find.descendant(of: custom, matching: endOffer), findsNothing);
          expect(
            find.textContaining('26,54', findRichText: true),
            findsNothing,
          );
          expect(
            find.descendant(of: retail, matching: endOffer),
            findsOneWidget,
          );
        } else {
          expect(endOffer, findsNothing);
        }
      },
    );
  }
}
