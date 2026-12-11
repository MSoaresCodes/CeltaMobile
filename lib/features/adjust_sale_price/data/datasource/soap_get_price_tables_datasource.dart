import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/datasource/datasource.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/models/models.dart';

class SoapGetPriceTablesDatasource implements ISoapGetPriceTablesDatasource {
  const SoapGetPriceTablesDatasource({required this.soapRequest});

  final SoapRequest soapRequest;

  @override
  Future<List<BSFPriceTableModel>> getPriceTables({
    required String workingUrl,
    required String crossIdentity,
    required int enterpriseCode,
  }) async {
    final response = await soapRequest.post(
      url: workingUrl,
      typeOfResponse: 'GetPriceTypesJsonResponse',
      soapAction: 'GetPriceTypesJson',
      serviceASMX: 'CeltaProductService.asmx',
      typeOfResult: 'GetPriceTypesJsonResult',
      parameters: {
        'parameters': jsonEncode({
          'CrossIdentity': crossIdentity,
          'EnterpriseCode': enterpriseCode,
        }),
      },
    );

    return (jsonDecode(response as String) as List)
        .map((row) => BSFPriceTableModel.fromJson(row as Map))
        .toList(growable: false);
  }
}
