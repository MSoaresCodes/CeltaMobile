import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/repositories/products/products.dart';
import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';
import 'package:celta_inventario/core/presentation/controllers/products/products.dart';
import 'package:celta_inventario/core/presentation/controllers/user_session/user_session.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../mocks/product_search_factory.dart';

class _SearchRepository extends Mock implements ILoadProductsRepository {}

class _LoadedSearch extends PaginatedProductSearchController {
  @override
  ProductSearchState build(SearchProductKey key) =>
      ProductSearchState(page: ProductSearchFactory.page().toEntity());
}

void main() {
  const identity = ProductSearchFactory.identity;
  final search = paginatedProductSearchControllerProvider(
    SearchProductKey(
      identity.enterpriseCode,
      BsRoutine.adjustSalePrice,
      Modules.adjustPrice,
    ),
  );
  final session = ProductSearchFactory.params.forPage(1);
  late _SearchRepository commerce;
  Future<ProductPageEntity> reloadCard() => commerce.search(
    params: session,
    searchParams: ProductSearchParams(
      enterpriseIds: [identity.enterpriseCode],
      routine: BsRoutine.adjustSalePrice,
      searchType: SearchType.exactProductPackingCode,
      searchValue: identity.productPackingCode.toString(),
    ),
  );
  late SoapProductsRepositorySpy mockSoapProductsRepository;
  late SoapGetPriceSchedulesRepositorySpy schedulesRepository;
  late UserSessionEntity userSessionEntity;
  late ProductEntity productEntity;
  late int enterpriseCode;

  Future<List<ProductEntity>> exactPacking() => mockSoapProductsRepository.load(
    workingUrl: userSessionEntity.supabaseEnterprise!.workingUrl!,
    searchType: SearchType.exactProductPackingCode,
    crossIdentity: userSessionEntity.user.CrossIdentity_Usuario!,
    enterpriseEntity: userSessionEntity.supabaseEnterprise!,
    getProductsDefaultParams: GetProductsJsonParams(
      searchValue: identity.productPackingCode.toString(),
      routine: BsRoutine.adjustSalePrice,
      enterpriseCodes: [enterpriseCode],
    ),
  );

  setUp(() {
    enterpriseCode = identity.enterpriseCode;
    commerce = _SearchRepository();
    mockSoapProductsRepository = SoapProductsRepositorySpy();
    schedulesRepository = SoapGetPriceSchedulesRepositorySpy()
      ..mockGetPriceSchedules([]);
    userSessionEntity = EntityFactory.makeUserSessionEntity(
      selectedEnterpriseCode: enterpriseCode,
    );
    productEntity =
        EntityFactory.makeProductEntity(
          enterpriseCode: enterpriseCode,
          productCode: identity.productCode,
          productPackingCode: identity.productPackingCode,
        ).copyWith(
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
        search.overrideWith(_LoadedSearch.new),
        loadProductsRepositoryProvider.overrideWithValue(commerce),
        productSearchRequestParamsProvider().overrideWith(
          (ref) async => session,
        ),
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
      'updateSelectedProduct loads the requested packing even when the PLU is shared',
      () async {
        final container = makeProviderContainer();
        addTearDown(container.dispose);
        final provider = selectedProductStateControllerProvider(
          enterpriseCode,
          productEntity.PLU!,
        );
        final other = productEntity.copyWith(ProductPackingCode: 22);
        when(exactPacking).thenAnswer((_) async => [other, productEntity]);
        await container
            .read(provider.notifier)
            .updateSelectedProduct(null, productPackingCode: 21);
        expect(await container.read(provider.future), productEntity);
        verify(exactPacking).called(1);
        when(exactPacking).thenAnswer((_) async => [other]);
        await container
            .read(provider.notifier)
            .updateSelectedProduct(null, productPackingCode: 21);
        expect(container.read(provider).hasError, isTrue);
      },
    );

    test(
      'updateSelectedProduct ignores a load that finishes after another selection',
      () async {
        final container = makeProviderContainer();
        addTearDown(container.dispose);
        final provider = selectedProductStateControllerProvider(
          enterpriseCode,
          productEntity.PLU!,
        );
        container.listen(provider, (_, _) {});
        final controller = container.read(provider.notifier);
        final pending = controller.updateSelectedProduct(
          null,
          productPackingCode: 21,
        );
        final other = productEntity.copyWith(ProductPackingCode: 22);
        await controller.updateSelectedProduct(other);
        await pending;
        expect(container.read(provider).value, other);
      },
    );

    test(
      'refreshAfterWrite replaces the Commerce card without resetting pagination',
      () async {
        final container = makeProviderContainer();
        addTearDown(container.dispose);
        container.listen(search, (_, _) {});
        final page = ProductSearchFactory.page().toJson();
        final row = (page['collection'] as List).single as Map;
        row['retailPracticedPrice'] = 23.45;
        page['actualPage'] = 1;
        page['hasMore'] = false;
        when(
          reloadCard,
        ).thenAnswer((_) async => ProductPageModel.fromJson(page).toEntity());
        final provider = selectedProductStateControllerProvider(
          enterpriseCode,
          productEntity.PLU!,
        );
        container.listen(provider, (_, _) {});
        await container
            .read(provider.notifier)
            .refreshAfterWrite(
              productCode: identity.productCode!,
              productPackingCode: identity.productPackingCode,
            );
        verify(reloadCard).called(1);
        final state = container.read(search);
        expect(state.products.single.retailPracticedPrice, 23.45);
        expect(state.lastPage, 2);
        expect(state.hasMore, isTrue);
      },
    );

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

      verifyZeroInteractions(mockSoapProductsRepository);
    });
  });
}
