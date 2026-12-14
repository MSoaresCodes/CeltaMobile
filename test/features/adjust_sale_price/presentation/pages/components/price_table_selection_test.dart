import 'package:celta_inventario/commom_widgets/commom_widgets.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/pages/components/components.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:celta_inventario/features/enterprises/presentation/controllers/controllers.dart';
import 'package:celta_inventario/localization/generated/generated.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../mocks/mocks.dart';

void main() {
  testWidgets(
    'selects editable tables and displays the current packing price',
    (tester) async {
      final enterprise = EntityFactory.makeEnterpriseEntity();
      final enterpriseCode = enterprise.Code!;
      final product = EntityFactory.makeProductEntity().copyWith(
        PriceCost: EntityFactory.makePriceCost().copyWith(
          RetailSuggestionPrice: 81.21,
          RetailMinimumPrice: 81.22,
          WholeSuggestionPrice: 82.21,
          WholeMinimumPrice: 82.22,
          ECommerceSuggestionPrice: 83.21,
          ECommerceMinimumPrice: 83.22,
        ),
        priceTypes: [
          EntityFactory.makeBSFProductPriceTypeEntity(code: 1, salePrice: 12),
          EntityFactory.makeBSFProductPriceTypeEntity(
            code: 1017,
            salePrice: 23.45,
            suggestionPrice: 26.50,
            minimumPrice: 22.50,
          ),
          EntityFactory.makeBSFProductPriceTypeEntity(
            code: 1019,
            salePrice: 34,
          ),
          EntityFactory.makeBSFProductPriceTypeEntity(
            code: 1020,
            salePrice: 999,
          ),
        ],
      );
      final plu = product.PLU!;
      final selectedProduct = selectedProductStateControllerProvider(
        enterpriseCode,
        plu,
      );
      final container = ProviderContainer.test(
        overrides: [
          selectedEnterpriseStateControllerProvider.overrideWith(
            () => FakeSelectedEnterpriseStateController(enterprise),
          ),
          selectedProduct.overrideWith(
            () => FakeSelectedProductStateController(product),
          ),
          adjustSalePriceCatalogProvider(enterpriseCode).overrideWith(
            (_) async => [
              EntityFactory.makeBSFPriceTableEntity(),
              EntityFactory.makeBSFPriceTableEntity(code: 2, name: 'Atacado'),
              EntityFactory.makeBSFPriceTableEntity(
                code: 3,
                name: 'E-commerce',
              ),
              EntityFactory.makeBSFPriceTableEntity(code: 1017, name: 'Clube'),
              EntityFactory.makeBSFPriceTableEntity(
                code: 1018,
                name: 'Nova tabela',
              ),
              EntityFactory.makeBSFPriceTableEntity(
                code: 1019,
                name: 'Somente venda',
                allowsOffer: false,
              ),
              EntityFactory.makeBSFPriceTableEntity(
                code: 1020,
                name: 'Restrita',
                userCanChange: false,
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Consumer(
                  builder: (_, ref, _) {
                    final packing = ref.watch(selectedProduct).value;
                    return Column(
                      children: [
                        PriceTableSelector(
                          enterpriseCode: enterpriseCode,
                          plu: plu,
                        ),
                        PricesTypesWidget(
                          enterpriseCode: enterpriseCode,
                          plu: plu,
                        ),
                        StartAndEndDates(
                          enterpriseCode: enterpriseCode,
                          plu: plu,
                        ),
                        if (packing != null)
                          PracticedSuggestionAndMinimumPrices(
                            product: packing,
                            enterpriseCode: enterpriseCode,
                          ),
                        PriceFieldAndConfirmButton(
                          enterpriseCode: enterpriseCode,
                          plu: plu,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final selector = find.byType(BaseDropDown<int>);
      final field = find.byType(EditableText);
      final mode = container.read(
        uIStateControllerProvider(enterpriseCode, plu).notifier,
      );
      Future<void> selectTable(String name) async {
        await tester.tap(selector);
        await tester.pumpAndSettle();
        expect(find.text('Restrita'), findsNothing);
        await tester.tap(find.text(name).last);
        await tester.pumpAndSettle();
      }

      void expectAmounts(String suggestion, String minimum) {
        expect(
          find.textContaining(suggestion, findRichText: true),
          findsOneWidget,
        );
        expect(
          find.textContaining(minimum, findRichText: true),
          findsOneWidget,
        );
      }

      expectAmounts('81,21', '81,22');
      await selectTable('Atacado');
      expectAmounts('82,21', '82,22');
      await selectTable('E-commerce');
      expectAmounts('83,21', '83,22');
      await selectTable('Retail');
      expect(find.textContaining('12,00', findRichText: true), findsOneWidget);
      await tester.enterText(field, '99');
      await mode.updateValues(selectedStartDate: DateTime(2026, 12, 20));
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(field).controller.text, '99');
      await selectTable('Clube');
      expect(tester.widget<EditableText>(field).controller.text, isEmpty);
      expect(find.textContaining('23,45', findRichText: true), findsOneWidget);
      expectAmounts('26,50', '22,50');

      await tester.enterText(field, '88');
      await mode.updateValues(selectedPriceType: PriceType.offer);
      await tester.pumpAndSettle();
      expect(find.text('Sem oferta ativa'), findsOneWidget);
      expect(tester.widget<EditableText>(field).controller.text, isEmpty);

      await selectTable('Nova tabela');
      expect(find.text('Sem preço nesta tabela'), findsOneWidget);
      expect(
        tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
        isNotNull,
      );

      await selectTable('Somente venda');
      expect(find.byType(Radio<PriceType>), findsNothing);
      expect(find.textContaining('34,00', findRichText: true), findsOneWidget);
      expect(
        container
            .read(uIStateControllerProvider(enterpriseCode, plu))
            .value
            ?.selectedPriceType,
        PriceType.sale,
      );

      final ProductEntity refreshed = product.copyWith(annulPriceTypes: true);
      await container
          .read(selectedProduct.notifier)
          .updateSelectedProduct(refreshed);
      await tester.pumpAndSettle();
      expect(find.text('Preço atual indisponível'), findsOneWidget);
    },
  );
}
