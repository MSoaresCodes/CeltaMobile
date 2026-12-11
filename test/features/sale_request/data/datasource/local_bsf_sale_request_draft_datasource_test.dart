import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/features/sale_request/data/datasource/datasource.dart';
import 'package:celta_inventario/features/sale_request/data/models/models.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:faker/faker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late ILocalBSFSaleRequestDraftDatasource sut;
  late MockBox hiveBox;

  late BSFSaleRequestEntity entity;
  late int enterpriseCode;
  late int requestTypeCode;
  late String databaseKey;

  void initInjections() {
    hiveBox = MockBox();
  }

  void initSut() {
    sut = LocalBSFSaleRequestDraftDatasource(hiveBox);
  }

  void initEntities() {
    entity = EntityFactory.makeBSFSaleRequestEntity();
    enterpriseCode = faker.randomGenerator.integer(300, min: 201);
    requestTypeCode = faker.randomGenerator.integer(100, min: 1);
    databaseKey = 'bsf_draft_${enterpriseCode}_$requestTypeCode';
  }

  setUp(() {
    initEntities();
    initInjections();
    initSut();
  });

  group('Save', () {
    test(
      'Should persist the draft mapped to JSON in Hive Box under correct key',
      () async {
        final model = BSFSaleRequestModel.fromEntity(entity);

        await sut.save(
          model,
          enterpriseCode: enterpriseCode,
          requestTypeCode: requestTypeCode,
        );

        verify(
          () => hiveBox.put(databaseKey, model.toJson(forDraft: true)),
        ).called(1);
      },
    );
  });

  group('Load', () {
    test(
      'Round-trips price metadata in Hive without sending it to Commerce',
      () async {
        final product = ProductModel.fromJson({
          ...ProductModel.fromEntity(
            EntityFactory.makeProductEntity(),
          ).toJson(),
          'ClassCode': 30,
          'PriceTypes': const [
            <dynamic, dynamic>{
              'PriceTypeCode': 10,
              'Name': 'Case',
              'AllowsOffer': false,
              'SalePrice': 80,
              'OfferPrice': 0,
              'EffectiveMinimumQuantity': 18,
              'ClassMinimumQuantity': 10.5,
              'IsAllowedToUser': false,
            },
          ],
        }).toEntity();
        final item = product.toBSFProductItemEntity().copyWith(
          value: 77,
          manualUnitPrice: 77,
          priceTypeCode: 10,
          priceTypeMinimumQuantity: 10,
          priceOrigin: SaleRequestPriceOrigin.manual,
          saleBlockadeDiscountType:
              SaleBlockadeDiscountType.blockadeByPriceType,
        );
        final model = BSFSaleRequestModel.fromEntity(
          entity.copyWith(
            products: [item],
            requestType: EntityFactory.makeBSFRequestTypeEntity().copyWith(
              fixedPriceTypeCode: 10,
              fixedPriceTypeName: 'Case',
            ),
          ),
        );
        hiveBox.mockGet(
          databaseKey,
          Map<dynamic, dynamic>.from(model.toJson(forDraft: true)),
        );

        final draft = await sut.load(
          enterpriseCode: enterpriseCode,
          requestTypeCode: requestTypeCode,
        );
        final loaded = draft!.toEntity().products!.single;
        expect(loaded.value, 77);
        expect(loaded.priceOrigin, SaleRequestPriceOrigin.manual);
        expect(loaded.manualUnitPrice, 77);
        expect(loaded.priceTypeCode, 10);
        expect(loaded.priceTypeMinimumQuantity, 10);
        expect(
          loaded.saleBlockadeDiscountType,
          SaleBlockadeDiscountType.blockadeByPriceType,
        );
        expect(loaded.toProductEntity(enterpriseCode).classCode, 30);
        final row = loaded.priceTypes!.single;
        expect(row.minimumQuantity, isNull);
        expect(row.effectiveMinimumQuantity, 18);
        expect(row.classMinimumQuantity, 10.5);
        expect(row.isAllowedToUser, isFalse);
        expect(draft.requestType!.fixedPriceTypeCode, 10);
        expect(draft.requestType!.fixedPriceTypeName, 'Case');
        expect(
          draft.products!.single.toJson().keys,
          isNot(contains('PriceOrigin')),
        );
        expect(
          draft.products!.single.toJson().keys,
          isNot(contains('PriceTypes')),
        );
        expect(
          draft.requestType!.toJson().keys,
          isNot(contains('FixedPriceTypeCode')),
        );
      },
    );

    test(
      'Should return correct BSFSaleRequestModel when entry exists in Hive Box',
      () async {
        final model = BSFSaleRequestModel.fromEntity(entity);
        hiveBox.mockGet(databaseKey, model.toJson());

        final result = await sut.load(
          enterpriseCode: enterpriseCode,
          requestTypeCode: requestTypeCode,
        );

        expect(result, model);
        expect(result?.products?.firstOrNull?.priceOrigin, isNull);
        verify(() => hiveBox.get(databaseKey)).called(1);
      },
    );

    test('Should return null when entry does not exist in Hive Box', () async {
      hiveBox.mockGet(databaseKey, null);

      final result = await sut.load(
        enterpriseCode: enterpriseCode,
        requestTypeCode: requestTypeCode,
      );

      expect(result, isNull);
      verify(() => hiveBox.get(databaseKey)).called(1);
    });
  });

  group('Clear', () {
    test(
      'Should remove the draft entry from Hive Box under correct key',
      () async {
        await sut.clear(
          enterpriseCode: enterpriseCode,
          requestTypeCode: requestTypeCode,
        );

        verify(() => hiveBox.delete(databaseKey)).called(1);
      },
    );
  });
}
