import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/models/models.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:celta_inventario/features/enterprises/presentation/controllers/controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

// --- Fakes and Mocks ---

void main() {
  late EnterpriseEntity fakeEnterprise;
  late ProductEntity fakeProduct;

  setUpAll(() {
    registerFallbackValue(const AsyncLoading<AdjustPriceUIModel>());
  });

  setUp(() {
    fakeEnterprise = EntityFactory.makeEnterpriseEntity(
      enterpriseParticipateEnterpriseGroup: false,
    );
    fakeProduct = EntityFactory.makeProductEntity(
      isFatherOfGrate: false,
      isChildOfGrate: false,
      inClass: false,
      alterationPriceForAllPackings: false,
      markUpdateClassInAdjustSalePriceIndividual: false,
    );
  });

  ProviderContainer makeProviderContainer({
    EnterpriseEntity? enterprise,
    ProductEntity? product,
    List<BSFPriceTableEntity>? tables,
  }) {
    return ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        selectedEnterpriseStateControllerProvider.overrideWith(
          () => FakeSelectedEnterpriseStateController(enterprise),
        ),
        selectedProductStateControllerProvider(
          enterprise!.Code!,
          fakeProduct.PLU!,
        ).overrideWith(() => FakeSelectedProductStateController(product)),
        adjustSalePriceCatalogProvider(enterprise.Code!).overrideWith(
          (ref) async =>
              tables ??
              [
                EntityFactory.makeBSFPriceTableEntity(),
                EntityFactory.makeBSFPriceTableEntity(
                  code: 2,
                  name: 'Wholesale',
                ),
              ],
        ),
      ],
    );
  }

  group('UIStateController', () {
    test(
      'keeps an editable selection across reloads and falls back if revoked',
      () async {
        final enterpriseCode = fakeEnterprise.Code!;
        final plu = fakeProduct.PLU!;
        final tables = [
          EntityFactory.makeBSFPriceTableEntity(code: 1017, name: 'Club'),
          EntityFactory.makeBSFPriceTableEntity(
            code: 1018,
            name: 'Sale only',
            allowsOffer: false,
          ),
          EntityFactory.makeBSFPriceTableEntity(),
          EntityFactory.makeBSFPriceTableEntity(
            code: 1019,
            userCanChange: false,
          ),
        ];
        final container = makeProviderContainer(
          enterprise: fakeEnterprise,
          product: fakeProduct,
          tables: tables,
        );
        addTearDown(container.dispose);
        final provider = uIStateControllerProvider(enterpriseCode, plu);
        container.listen(provider, (_, _) {});
        final initial = await container.read(provider.future);
        expect(initial.editableTables.map((table) => table.code), [
          1017,
          1018,
          1,
        ]);
        expect(initial.selectedTable?.code, 1);

        final controller = container.read(provider.notifier);
        await controller.updateValues(
          selectedTableCode: 1017,
          selectedPriceType: PriceType.offer,
        );
        await controller.updateValues(selectedTableCode: 1019);
        expect(
          (await container.read(provider.future)).selectedTable?.code,
          1017,
        );

        await container
            .read(
              selectedProductStateControllerProvider(
                enterpriseCode,
                plu,
              ).notifier,
            )
            .updateSelectedProduct(fakeProduct.copyWith(Name: 'Reloaded'));
        final reloaded = await container.read(provider.future);
        expect(reloaded.selectedTable?.code, 1017);
        expect(reloaded.selectedPriceType, PriceType.offer);

        tables.removeWhere((table) => table.code == 1017 || table.code == 1);
        container.invalidate(adjustSalePriceCatalogProvider(enterpriseCode));
        final fallback = await container.read(provider.future);
        expect(fallback.selectedTable?.code, 1018);
        expect(fallback.selectedPriceType, PriceType.sale);

        await container
            .read(provider.notifier)
            .updateValues(selectedPriceType: PriceType.offer);
        expect(
          (await container.read(provider.future)).selectedPriceType,
          PriceType.sale,
        );
      },
    );

    test('leaves the selection empty when every table is restricted', () async {
      final container = makeProviderContainer(
        enterprise: fakeEnterprise,
        tables: [EntityFactory.makeBSFPriceTableEntity(userCanChange: false)],
      );
      addTearDown(container.dispose);
      final state = await container.read(
        uIStateControllerProvider(
          fakeEnterprise.Code!,
          fakeProduct.PLU!,
        ).future,
      );
      expect(state.editableTables, isEmpty);
      expect(state.selectedTable, isNull);
      expect(state.legacySaleType, isNull);
    });

    group('build', () {
      test(
        'should initialize with grid replication if product is father of grate',
        () async {
          // Arrange
          final product = fakeProduct.copyWith(IsFatherOfGrate: true);
          final container = makeProviderContainer(
            enterprise: fakeEnterprise,
            product: product,
          );
          addTearDown(container.dispose);

          // Act
          final state = await container.read(
            uIStateControllerProvider(
              fakeEnterprise.Code!,
              product.PLU!,
            ).future,
          );

          // Assert
          expect(state.availableReplications, contains(ReplicationTypes.grid));
        },
      );

      test(
        'should initialize with operationalGrouping if enterprise is in group',
        () async {
          // Arrange
          final enterprise = fakeEnterprise.copyWith(
            EnterpriseParticipateEnterpriseGroup: true,
          );
          final container = makeProviderContainer(enterprise: enterprise);
          addTearDown(container.dispose);

          // Act
          final state = await container.read(
            uIStateControllerProvider(
              fakeEnterprise.Code!,
              fakeProduct.PLU!,
            ).future,
          );

          // Assert
          expect(
            state.availableReplications,
            contains(ReplicationTypes.operationalGrouping),
          );
          // It should also be selected by default according to logic
          expect(
            state.selectedReplications,
            contains(ReplicationTypes.operationalGrouping),
          );
        },
      );

      test(
        'should select packings by default if product flag is true',
        () async {
          // Arrange
          final product = fakeProduct.copyWith(
            AlterationPriceForAllPackings: true,
          );
          final container = makeProviderContainer(
            enterprise: fakeEnterprise,
            product: product,
          );
          addTearDown(container.dispose);

          // Act
          final state = await container.read(
            uIStateControllerProvider(
              fakeEnterprise.Code!,
              product.PLU!,
            ).future,
          );

          // Assert
          expect(
            state.selectedReplications,
            contains(ReplicationTypes.packings),
          );
        },
      );
    });

    group('updateValues', () {
      test('should toggle replication (add if absent)', () async {
        // Arrange
        final container = makeProviderContainer(enterprise: fakeEnterprise);
        addTearDown(container.dispose);

        // Wait for build
        await container.read(
          uIStateControllerProvider(
            fakeEnterprise.Code!,
            fakeProduct.PLU!,
          ).future,
        );
        final notifier = container.read(
          uIStateControllerProvider(
            fakeEnterprise.Code!,
            fakeProduct.PLU!,
          ).notifier,
        );

        // Act
        await notifier.updateValues(selectedReplication: ReplicationTypes.grid);

        // Assert
        final finalState = container
            .read(
              uIStateControllerProvider(fakeEnterprise.Code!, fakeProduct.PLU!),
            )
            .value;
        expect(
          finalState!.selectedReplications,
          contains(ReplicationTypes.grid),
        );
      });

      test('should toggle replication (remove if present)', () async {
        // Arrange
        final product = fakeProduct.copyWith(
          AlterationPriceForAllPackings: true,
        );
        final container = makeProviderContainer(
          enterprise: fakeEnterprise,
          product: product,
        );
        addTearDown(container.dispose);

        await container.read(
          uIStateControllerProvider(fakeEnterprise.Code!, product.PLU!).future,
        );
        final notifier = container.read(
          uIStateControllerProvider(
            fakeEnterprise.Code!,
            product.PLU!,
          ).notifier,
        );

        // Act
        await notifier.updateValues(
          selectedReplication: ReplicationTypes.packings,
        );

        // Assert
        final finalState = container
            .read(uIStateControllerProvider(fakeEnterprise.Code!, product.PLU!))
            .value;
        expect(
          finalState!.selectedReplications,
          isNot(contains(ReplicationTypes.packings)),
        );
      });

      test('should update dates and types correctly', () async {
        // Arrange
        final container = makeProviderContainer(enterprise: fakeEnterprise);
        addTearDown(container.dispose);

        await container.read(
          uIStateControllerProvider(
            fakeEnterprise.Code!,
            fakeProduct.PLU!,
          ).future,
        );
        final notifier = container.read(
          uIStateControllerProvider(
            fakeEnterprise.Code!,
            fakeProduct.PLU!,
          ).notifier,
        );

        final startDate = DateTime.now();
        final endDate = DateTime.now().add(const Duration(days: 7));
        const saleType = SaleType.whole;
        const priceType = PriceType.offer;

        // Act
        await notifier.updateValues(
          selectedStartDate: startDate,
          selectedEndDate: endDate,
          selectedTableCode: saleType.code,
          selectedPriceType: priceType,
        );

        // Assert
        final finalState = container
            .read(
              uIStateControllerProvider(fakeEnterprise.Code!, fakeProduct.PLU!),
            )
            .value!;
        expect(finalState.selectedStartDate, startDate);
        expect(finalState.selectedEndDate, endDate);
        expect(finalState.selectedTable?.code, saleType.code);
        expect(finalState.selectedPriceType, priceType);
      });

      test('should change end date correctly', () async {
        // Arrange
        final container = makeProviderContainer(enterprise: fakeEnterprise);
        addTearDown(container.dispose);

        await container.read(
          uIStateControllerProvider(
            fakeEnterprise.Code!,
            fakeProduct.PLU!,
          ).future,
        );
        final state1 = container
            .read(
              uIStateControllerProvider(fakeEnterprise.Code!, fakeProduct.PLU!),
            )
            .value!;
        expect(state1.selectedStartDate, isNull);

        final notifier = container.read(
          uIStateControllerProvider(
            fakeEnterprise.Code!,
            fakeProduct.PLU!,
          ).notifier,
        );

        final startDate = DateTime.now();
        final endDate = DateTime.now().add(const Duration(days: 7));

        // Act
        await notifier.updateValues(
          selectedStartDate: startDate,
          selectedEndDate: endDate,
        );
        // Assert
        final state2 = container
            .read(
              uIStateControllerProvider(fakeEnterprise.Code!, fakeProduct.PLU!),
            )
            .value!;
        expect(state2.selectedStartDate, isNotNull);
        expect(state2.selectedEndDate, isNotNull);

        // Act
        await notifier.updateValues(
          selectedStartDate: startDate,
          isChangingEndDate: true,
        );
        // Assert
        final state3 = container
            .read(
              uIStateControllerProvider(fakeEnterprise.Code!, fakeProduct.PLU!),
            )
            .value!;
        expect(state3.selectedEndDate, isNull);
      });
    });
    group('updateValues loading state', () {
      test('should emit loading then data', () async {
        // Arrange
        final container = makeProviderContainer(enterprise: fakeEnterprise);
        addTearDown(container.dispose);
        await container.read(
          uIStateControllerProvider(
            fakeEnterprise.Code!,
            fakeProduct.PLU!,
          ).future,
        );

        final states = <AsyncValue<AdjustPriceUIModel>>[];
        container.listen(
          uIStateControllerProvider(fakeEnterprise.Code!, fakeProduct.PLU!),
          (p, n) => states.add(n),
        );

        // Act
        await container
            .read(
              uIStateControllerProvider(
                fakeEnterprise.Code!,
                fakeProduct.PLU!,
              ).notifier,
            )
            .updateValues(isSelectedClass: true);

        // Assert
        expect(states.first, isA<AsyncLoading>());
        expect(states.last, isA<AsyncData>());
        expect(states.last.value!.isSelectedClass, isTrue);
      });
    });
  });
}
