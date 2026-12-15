import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../sale_movement_test_factory.dart';

class SaleMovementHttpClientMock extends Mock implements HttpClient {}

void main() {
  final params = SaleMovementTestFactory.makeRequestParams();
  final billingDay = DateTime(2026, 12, 31, 18);
  final queries = [
    SaleMovementQuery.daily(
      enterpriseId: 42,
      billingDay: billingDay,
      page: 2,
      cancelled: true,
      documentNumber: '00123',
    ),
    SaleMovementQuery.daily(enterpriseId: 43, billingDay: billingDay),
    SaleMovementQuery.details(
      enterpriseId: 42,
      billingDay: billingDay,
      documentNumber: '00123',
    ),
  ];

  for (final query in queries) {
    final details = query.includesDetails;
    test(
      'search sends the ${details
          ? 'expanded'
          : query.cancelled
          ? 'cancelled'
          : 'non-cancelled'} request for one day',
      () async {
        final client = SaleMovementHttpClientMock();
        final datasource = EcSaleMovementDatasource(client);
        final body = {
          'enterpriseIds': [query.enterpriseId],
          'dateHourOfBilling': {
            'startDate': '2026-12-31T00:00:00.000',
            'endDate': '2026-12-31T23:59:59.997',
          },
          'DocumentNumbers': query.documentNumber == null ? null : ['00123'],
          'onlyCancelled': !details && query.cancelled,
          'OnlyNotCancelled': !details && !query.cancelled,
          'MountFiscalNoteType': details,
          'MountCustomer': details,
          'MountSeller': details,
          'MountProducts': details,
          'MountPaymentFinalizations': details,
          'ActualPage': query.page,
          'RecordsByPage': 100,
        };
        when(
          () => client.request(
            url: '${params.workingUrl}/api/salemovements',
            method: 'post',
            headers: params.toHeaders(),
            body: body,
          ),
        ).thenAnswer(
          (_) async => {
            'totalRecords': 101,
            'recordsByPage': 100,
            'recordsOnThisPage': 1,
            'totalPages': 2,
            'actualPage': query.page,
            'collection': [
              {
                'id': 17,
                'documentNumber': '00123',
                'totalLiquid': 12,
                if (details) 'fiscalNoteType': {'name': 'Receipt'},
                if (details) 'customer': {'name': 'Test customer'},
                if (details) 'seller': {'name': 'Test seller'},
                if (details)
                  'products': [
                    {
                      'quantity': 2,
                      'product': {'name': 'Coffee'},
                    },
                  ],
                if (details)
                  'paymentFinalizations': [
                    {
                      'value': 12,
                      'finalization': {'name': 'Cash'},
                    },
                  ],
              },
            ],
          },
        );

        final result = (await datasource.search(params, query)).toEntity();

        verify(
          () => client.request(
            url: '${params.workingUrl}/api/salemovements',
            method: 'post',
            headers: params.toHeaders(),
            body: body,
          ),
        ).called(1);
        expect(result.totalPages, 2);
        final sale = result.collection.single;
        expect(sale.id, 17);
        expect(sale.documentNumber, '00123');
        expect(sale.totalLiquid, 12.0);
        expect(sale.fiscalNoteType?.name, details ? 'Receipt' : null);
        expect(sale.customer?.name, details ? 'Test customer' : null);
        expect(sale.seller?.name, details ? 'Test seller' : null);
        expect(sale.products?.single.product?.name, details ? 'Coffee' : null);
        expect(
          sale.paymentFinalizations?.single.finalization?.name,
          details ? 'Cash' : null,
        );
      },
    );
  }
}
