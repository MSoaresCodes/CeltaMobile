import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:faker/faker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late SoapProductsRepositorySpy mockSoapProductsRepository;
  late SoapGetPriceSchedulesRepositorySpy schedulesRepository;
  late UserSessionEntity userSessionEntity;
  late ProductEntity productEntity;
  late int enterpriseCode;

  setUp(() {
    enterpriseCode = faker.randomGenerator.integer(100);
    mockSoapProductsRepository = SoapProductsRepositorySpy();
    schedulesRepository = SoapGetPriceSchedulesRepositorySpy()
      ..mockGetPriceSchedules([]);
    userSessionEntity = EntityFactory.makeUserSessionEntity(
      selectedEnterpriseCode: enterpriseCode,
    );
    productEntity = EntityFactory.makeProductEntity().copyWith(
      priceTypes: [
        EntityFactory.makeBSFProductPriceTypeEntity(
          code: 1017,
          salePrice: 23.45,
        ),
      ],
    );

    registerFallbackValue(BsRoutine.adjustSalePrice);
    registerFallbackValue(SearchType.dynamic);

    mockSoapProductsRepository.mockLoad([productEntity]);
  });

  setUpAll(() {
    registerFallbackValue(EntityFactory.makeEnterpriseEntity());
    registerFallbackValue(EntityFactory.makeGetProductsJsonParams());
  });

  ProviderContainer makeProviderContainer() {
    return ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        soapGetPriceSchedulesRepositoryProvider.overrideWithValue(
          schedulesRepository,
        ),
        soapLoadProductsRepositoryProvider.overrideWithValue(
          mockSoapProductsRepository,
        ),
        validatedUserSessionProvider.overrideWith(
          () => FakeValidatedUserSession(
            UserSessionModel.fromEntity(userSessionEntity),
          ),
        ),
        enterprisesStateControllerProvider(
          enterpriseCode: enterpriseCode,
        ).overrideWith(
          () => FakeEnterprisesStateController([
            userSessionEntity.supabaseEnterprise!,
          ]),
        ),
      ],
    );
  }

  group('build', () {
    test('should return null when build', () async {
      final container = makeProviderContainer();
      final state = await container.read(
        selectedProductStateControllerProvider(
          enterpriseCode,
          productEntity.PLU!,
        ).future,
      );

      expect(state, isNull);
    });
  });

  group('Update selected product', () {
    test(
      'refreshAfterWrite reloads the packing silently and shows schedule loading',
      () async {
        final container = makeProviderContainer();
        addTearDown(container.dispose);
        final plu = productEntity.PLU!;
        final packingCode = productEntity.ProductPackingCode!;
        final productCode = productEntity.ProductCode!;
        final provider = selectedProductStateControllerProvider(
          enterpriseCode,
          plu,
        );
        final packingStates = <AsyncValue<ProductEntity?>>[];
        container.listen(provider, (_, next) => packingStates.add(next));
        final schedulesProvider = priceSchedulesStateControllerProvider(
          enterpriseCode,
          plu,
        );
        final scheduleLoading = <bool>[];
        container.listen(
          schedulesProvider,
          (_, next) => scheduleLoading.add(next.isLoading),
        );
        await container
            .read(provider.notifier)
            .refreshAfterWrite(
              productCode: productCode,
              productPackingCode: packingCode,
            );
        expect(await container.read(provider.future), productEntity);
        expect(packingStates, [isA<AsyncData<ProductEntity?>>()]);
        expect(scheduleLoading, [true, false]);
        expect(
          await container.read(
            priceSchedulesStateControllerProvider(enterpriseCode, plu).future,
          ),
          isEmpty,
        );
        verify(
          () => schedulesRepository.getPriceSchedules(
            workingUrl: userSessionEntity.supabaseEnterprise!.workingUrl!,
            crossIdentity: userSessionEntity.user.CrossIdentity_Usuario!,
            enterpriseCode: enterpriseCode,
            productCode: productCode,
            productPackingCode: packingCode,
          ),
        ).called(1);
      },
    );

    test(
      'should load the product remotely when select product with null value',
      () async {
        final provider = selectedProductStateControllerProvider(
          enterpriseCode,
          productEntity.PLU!,
        );
        final container = makeProviderContainer();

        final result = await container.read(provider.future);
        expect(result, isNull);

        await container.read(provider.notifier).updateSelectedProduct(null);

        final state = await container.read(provider.future);
        expect(state, productEntity);
        expect(state?.priceTypes?.single.priceTypeCode, 1017);

        verify(
          () => mockSoapProductsRepository.load(
            workingUrl: userSessionEntity.supabaseEnterprise!.workingUrl!,
            searchType: SearchType.dynamic,
            crossIdentity: userSessionEntity.user.CrossIdentity_Usuario!,
            enterpriseEntity: userSessionEntity.supabaseEnterprise!,
            getProductsDefaultParams: GetProductsJsonParams(
              searchValue: productEntity.PLU!,
              routine: BsRoutine.adjustSalePrice,
              enterpriseCodes: [enterpriseCode],
            ),
          ),
        ).called(1);
      },
    );

    test('should not call repository when product is not null', () async {
      final provider = selectedProductStateControllerProvider(
        enterpriseCode,
        productEntity.PLU!,
      );
      final container = makeProviderContainer();
      final states = <AsyncValue<ProductEntity?>>[];
      container.listen(provider, (_, next) => states.add(next));

      final result = await container.read(provider.future);

      expect(result, isNull);

      await container
          .read(provider.notifier)
          .updateSelectedProduct(productEntity);

      expect(states, [isA<AsyncData>()]);

      final state = await container.read(provider.future);
      expect(state, productEntity);

      verifyNever(
        () => mockSoapProductsRepository.load(
          workingUrl: any(named: 'workingUrl'),
          searchType: any(named: 'searchType'),
          crossIdentity: any(named: 'crossIdentity'),
          enterpriseEntity: any(named: 'enterpriseEntity'),
          getProductsDefaultParams: any(named: 'getProductsDefaultParams'),
        ),
      );
    });
  });
}
