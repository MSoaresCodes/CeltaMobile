import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';

class EcSaleMovementDatasource implements IEcSaleMovementDatasource {
  final HttpClient _httpClient;

  const EcSaleMovementDatasource(this._httpClient);

  @override
  Future<SaleMovementModel> search(
    EcRequestParams params,
    SaleMovementQuery query,
  ) async {
    final day = query.billingDay;
    final start = DateTime(day.year, day.month, day.day);
    // SQL Server datetime rounds to increments of roughly three milliseconds.
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 997);
    final document = query.documentNumber;
    final details = query.includesDetails;

    final response = await _httpClient.request(
      url: '${params.workingUrl}/api/salemovements',
      method: 'post',
      headers: params.toHeaders(),
      body: {
        ...params.toMap(),
        'enterpriseIds': [query.enterpriseId],
        'dateHourOfBilling': {
          'startDate': start.toIso8601String(),
          'endDate': end.toIso8601String(),
        },
        'DocumentNumbers': document == null ? null : [document],
        'onlyCancelled': !details && query.cancelled,
        'OnlyNotCancelled': !details && !query.cancelled,
        'MountFiscalNoteType': details,
        'MountCustomer': details,
        'MountSeller': details,
        'MountProducts': details,
        'MountPaymentFinalizations': details,
        'ActualPage': query.page,
        'RecordsByPage': 100,
      },
    );

    return SaleMovementModel.fromJson(response as Map);
  }
}
