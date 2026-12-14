import 'dart:convert';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/datasource/datasource.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:faker/faker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late SoapAdjustSalePriceDatasource sut;

  late SoapRequestSpy soapAdapter;

  late String workingUrl;
  late String crossIdentity;
  late int enterpriseCode;
  late int productCode;
  late int productPackingCode;
  late BSFInternalPriceType saleType;
  late List<ReplicationTypes> replications;

  void initSut() {
    sut = SoapAdjustSalePriceDatasource(soapRequest: soapAdapter);
  }

  void initInjections() {
    soapAdapter = SoapRequestSpy();
  }

  void mockSuccess() => soapAdapter.mockPost('OK');

  void initEntities() {
    workingUrl = faker.internet.httpUrl();
    crossIdentity = faker.guid.guid();
    enterpriseCode = faker.randomGenerator.integer(100);
    productCode = faker.randomGenerator.integer(100);
    productPackingCode = faker.randomGenerator.integer(100);
    saleType =
        BSFInternalPriceType.values[faker.randomGenerator.integer(
          BSFInternalPriceType.values.length,
        )];
    replications = [
      ReplicationTypes.values[faker.randomGenerator.integer(
        ReplicationTypes.values.length,
      )],
    ];
  }

  setUp(() {
    initEntities();
    initInjections();
    initSut();
    mockSuccess();
  });

  group("Offer", () {
    test(
      'returns permission rejection and rejects an empty result without OK',
      () async {
        const rejection = 'Usuário sem permissão para alterar a tabela';
        final now = DateTime(2026, 12, 11, 10);
        for (final response in [rejection, []]) {
          soapAdapter.mockPost(response);
          await expectLater(
            sut.confirm(
              workingUrl: workingUrl,
              crossIdentity: crossIdentity,
              enterpriseCode: enterpriseCode,
              productCode: productCode,
              productPackingCode: productPackingCode,
              priceTypeCode: 1017,
              replications: [],
              offerParams: null,
              retailParams: const RetailParams(
                price: 12,
                effectuationDatePrice: null,
              ),
              now: now,
            ),
            throwsA(
              isA<BsError>().having(
                (error) => error.message,
                'message',
                response is String
                    ? rejection
                    : CoreFailure.invalidResponseStructure.message(const []),
              ),
            ),
          );
        }
      },
    );

    test(
      'ends a custom-table offer with its code and no replication',
      () async {
        final now = DateTime(2026, 12, 11, 10);
        await sut.confirm(
          workingUrl: workingUrl,
          crossIdentity: crossIdentity,
          enterpriseCode: enterpriseCode,
          productCode: productCode,
          productPackingCode: productPackingCode,
          priceTypeCode: 1017,
          replications: [],
          offerParams: OfferParams(
            price: 0,
            effectuationDateOffer: now,
            endDateOffer: null,
          ),
          retailParams: null,
          now: now,
        );

        verify(
          () => soapAdapter.post(
            url: workingUrl,
            parameters: {
              'parameters': json.encode({
                'CrossIdentity': crossIdentity,
                'EnterpriseCode': enterpriseCode,
                'ProductCode': productCode,
                'ProductPackingCode': productPackingCode,
                'UpdatePriceClass': false,
                'UpdatePackings': false,
                'UpdateEnterpriseGroup': false,
                'UpdateGrate': false,
                'PriceTypeCode': 1017,
                'Offer': 0.0,
                'EffectuationDateOffer': now.toIso8601String(),
              }),
            },
            typeOfResponse: 'AdjustSalePriceResponse',
            typeOfResult: null,
            soapAction: 'AdjustSalePrice',
            serviceASMX: 'CeltaProductService.asmx',
          ),
        ).called(1);
      },
    );

    test(
      'should save with correct params when pass offer WITHOUT effectuation date and end date',
      () async {
        final now = DateTime.now();
        final price = faker.randomGenerator.decimal();

        await sut.confirm(
          workingUrl: workingUrl,
          crossIdentity: crossIdentity,
          enterpriseCode: enterpriseCode,
          productCode: productCode,
          productPackingCode: productPackingCode,
          priceTypeCode: saleType.code,
          replications: replications,
          now: now,
          offerParams: OfferParams(
            price: price,
            effectuationDateOffer: null,
            endDateOffer: null,
          ),
          retailParams: RetailParams(
            price: price,
            effectuationDatePrice: DateTime.now(),
          ),
        );

        verify(
          () => soapAdapter.post(
            url: workingUrl,
            parameters: {
              "parameters": json.encode({
                "CrossIdentity": crossIdentity,
                "EnterpriseCode": enterpriseCode,
                "ProductCode": productCode,
                "ProductPackingCode": productPackingCode,
                "UpdatePriceClass": replications.contains(
                  ReplicationTypes.classess,
                ),
                "UpdatePackings": replications.contains(
                  ReplicationTypes.packings,
                ),
                "UpdateEnterpriseGroup": replications.contains(
                  ReplicationTypes.operationalGrouping,
                ),
                "UpdateGrate": replications.contains(ReplicationTypes.grid),
                "PriceTypeCode": saleType.code,
                "Offer": price,
                "EffectuationDateOffer": now.toIso8601String(),
              }),
            },
            typeOfResponse: 'AdjustSalePriceResponse',
            typeOfResult: null,
            soapAction: 'AdjustSalePrice',
            serviceASMX: 'CeltaProductService.asmx',
          ),
        ).called(1);
      },
    );
    test(
      'should save with correct params when pass offer WITH effectuation date and end date',
      () async {
        final now = DateTime.now();
        final price = faker.randomGenerator.decimal();
        final effectuationDateOffer = faker.date.dateTime();
        final endDateOffer = faker.date.dateTime();

        await sut.confirm(
          workingUrl: workingUrl,
          crossIdentity: crossIdentity,
          enterpriseCode: enterpriseCode,
          productCode: productCode,
          productPackingCode: productPackingCode,
          priceTypeCode: 1017,
          replications: replications,
          now: now,
          offerParams: OfferParams(
            price: price,
            effectuationDateOffer: effectuationDateOffer,
            endDateOffer: endDateOffer,
          ),
          retailParams: RetailParams(
            price: price,
            effectuationDatePrice: DateTime.now(),
          ),
        );

        verify(
          () => soapAdapter.post(
            url: workingUrl,
            parameters: {
              "parameters": json.encode({
                "CrossIdentity": crossIdentity,
                "EnterpriseCode": enterpriseCode,
                "ProductCode": productCode,
                "ProductPackingCode": productPackingCode,
                "UpdatePriceClass": replications.contains(
                  ReplicationTypes.classess,
                ),
                "UpdatePackings": replications.contains(
                  ReplicationTypes.packings,
                ),
                "UpdateEnterpriseGroup": replications.contains(
                  ReplicationTypes.operationalGrouping,
                ),
                "UpdateGrate": replications.contains(ReplicationTypes.grid),
                "PriceTypeCode": 1017,
                "Offer": price,
                "EffectuationDateOffer": effectuationDateOffer
                    .toIso8601String(),
                "EndDateOffer": endDateOffer.toIso8601String(),
              }),
            },
            typeOfResponse: 'AdjustSalePriceResponse',
            typeOfResult: null,
            soapAction: 'AdjustSalePrice',
            serviceASMX: 'CeltaProductService.asmx',
          ),
        ).called(1);
      },
    );
  });
  group("Sale retail", () {
    test(
      'should save with correct params when pass sale retail WITHOUT effectuation date',
      () async {
        final now = DateTime.now();
        final price = faker.randomGenerator.decimal();

        await sut.confirm(
          workingUrl: workingUrl,
          crossIdentity: crossIdentity,
          enterpriseCode: enterpriseCode,
          productCode: productCode,
          productPackingCode: productPackingCode,
          priceTypeCode: 1017,
          replications: replications,
          now: now,
          offerParams: null,
          retailParams: RetailParams(price: price, effectuationDatePrice: null),
        );

        verify(
          () => soapAdapter.post(
            url: workingUrl,
            parameters: {
              "parameters": json.encode({
                "CrossIdentity": crossIdentity,
                "EnterpriseCode": enterpriseCode,
                "ProductCode": productCode,
                "ProductPackingCode": productPackingCode,
                "UpdatePriceClass": replications.contains(
                  ReplicationTypes.classess,
                ),
                "UpdatePackings": replications.contains(
                  ReplicationTypes.packings,
                ),
                "UpdateEnterpriseGroup": replications.contains(
                  ReplicationTypes.operationalGrouping,
                ),
                "UpdateGrate": replications.contains(ReplicationTypes.grid),
                "PriceTypeCode": 1017,
                "Price": price,
                "EffectuationDatePrice": now.toIso8601String(),
              }),
            },
            typeOfResponse: 'AdjustSalePriceResponse',
            typeOfResult: null,
            soapAction: 'AdjustSalePrice',
            serviceASMX: 'CeltaProductService.asmx',
          ),
        ).called(1);
      },
    );
    test(
      'should save with correct params when pass sale retail WITH effectuation date',
      () async {
        final now = DateTime.now();
        final price = faker.randomGenerator.decimal();
        final effectuationDatePrice = faker.date.dateTime();

        await sut.confirm(
          workingUrl: workingUrl,
          crossIdentity: crossIdentity,
          enterpriseCode: enterpriseCode,
          productCode: productCode,
          productPackingCode: productPackingCode,
          priceTypeCode: saleType.code,
          replications: replications,
          now: now,
          offerParams: null,
          retailParams: RetailParams(
            price: price,
            effectuationDatePrice: effectuationDatePrice,
          ),
        );

        verify(
          () => soapAdapter.post(
            url: workingUrl,
            parameters: {
              "parameters": json.encode({
                "CrossIdentity": crossIdentity,
                "EnterpriseCode": enterpriseCode,
                "ProductCode": productCode,
                "ProductPackingCode": productPackingCode,
                "UpdatePriceClass": replications.contains(
                  ReplicationTypes.classess,
                ),
                "UpdatePackings": replications.contains(
                  ReplicationTypes.packings,
                ),
                "UpdateEnterpriseGroup": replications.contains(
                  ReplicationTypes.operationalGrouping,
                ),
                "UpdateGrate": replications.contains(ReplicationTypes.grid),
                "PriceTypeCode": saleType.code,
                "Price": price,
                "EffectuationDatePrice": effectuationDatePrice
                    .toIso8601String(),
              }),
            },
            typeOfResponse: 'AdjustSalePriceResponse',
            typeOfResult: null,
            soapAction: 'AdjustSalePrice',
            serviceASMX: 'CeltaProductService.asmx',
          ),
        ).called(1);
      },
    );
  });
}
