import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/datasource/datasource.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';

class SoapAdjustSalePriceDatasource implements ISoapAdjustSalePriceDatasource {
  final SoapRequest soapRequest;
  SoapAdjustSalePriceDatasource({required this.soapRequest});

  @override
  Future<void> confirm({
    required String workingUrl,
    required String crossIdentity,
    required int enterpriseCode,
    required int productCode,
    required int productPackingCode,
    required int priceTypeCode,
    required List<ReplicationTypes> replications,
    required OfferParams? offerParams,
    required RetailParams? retailParams,
    required DateTime now,
  }) async {
    if (priceTypeCode <= 0) {
      throw ArgumentError.value(
        priceTypeCode,
        'priceTypeCode',
        'Must be positive',
      );
    }
    Map<String, dynamic> params = {
      "CrossIdentity": crossIdentity,
      "EnterpriseCode": enterpriseCode,
      "ProductCode": productCode,
      "ProductPackingCode": productPackingCode,
      "UpdatePriceClass": replications.contains(ReplicationTypes.classess),
      "UpdatePackings": replications.contains(ReplicationTypes.packings),
      "UpdateEnterpriseGroup": replications.contains(
        ReplicationTypes.operationalGrouping,
      ),
      "UpdateGrate": replications.contains(ReplicationTypes.grid),
      "PriceTypeCode": priceTypeCode,
    };

    if (offerParams != null) {
      params.addAll({
        "Offer": offerParams.price,
        "EffectuationDateOffer": (offerParams.effectuationDateOffer ?? now)
            .toIso8601String(),
      });
      if (offerParams.endDateOffer != null) {
        params["EndDateOffer"] = offerParams.endDateOffer!.toIso8601String();
      }
    } else if (retailParams != null) {
      params.addAll({
        "Price": retailParams.price,
        "EffectuationDatePrice": (retailParams.effectuationDatePrice ?? now)
            .toIso8601String(),
      });
    }

    final status = await soapRequest.post(
      url: workingUrl,
      parameters: {"parameters": json.encode(params)},
      typeOfResponse: 'AdjustSalePriceResponse',
      typeOfResult: null,
      soapAction: 'AdjustSalePrice',
      serviceASMX: 'CeltaProductService.asmx',
    );
    if (status is! String || status.isEmpty) {
      throw BsError.localized(CoreFailure.invalidResponseStructure);
    }
    if (status != 'OK') throw BsError(status);
  }
}
