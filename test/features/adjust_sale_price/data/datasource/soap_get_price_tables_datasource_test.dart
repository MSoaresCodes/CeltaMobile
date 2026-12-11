import 'dart:convert';

import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/infraestructure/infrastructure.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/datasource/datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:mocktail/mocktail.dart';

class _Client extends Mock implements Client {}

void main() {
  const workingUrl = 'https://example.test';
  final url = Uri.parse('$workingUrl/ccs/CeltaProductService.asmx');
  const headers = {
    'Content-Type': 'text/xml; charset=utf-8',
    'SOAPAction': 'http://celtaware.com.br/GetPriceTypesJson',
  };
  late _Client client;
  late SoapGetPriceTablesDatasource datasource;

  setUp(() {
    client = _Client();
    datasource = SoapGetPriceTablesDatasource(soapRequest: SoapAdapter(client));
  });

  void respond(
    String identity, {
    required String status,
    required List<Map> tables,
  }) {
    final body =
        '<?xml version="1.0" encoding="utf-8"?>'
        '<soap12:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xmlns:xsd="http://www.w3.org/2001/XMLSchema" '
        'xmlns:soap12="http://www.w3.org/2003/05/soap-envelope">'
        '<soap12:Body><GetPriceTypesJson xmlns="http://celtaware.com.br/">'
        '<parameters>{&quot;CrossIdentity&quot;:&quot;$identity&quot;,'
        '&quot;EnterpriseCode&quot;:42}</parameters>'
        '</GetPriceTypesJson></soap12:Body></soap12:Envelope>';

    when(() => client.post(url, body: body, headers: headers)).thenAnswer(
      (_) async => Response(
        '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">'
        '<soap:Body><GetPriceTypesJsonResponse xmlns="http://celtaware.com.br/">'
        '<GetPriceTypesJsonResult>${jsonEncode(tables)}</GetPriceTypesJsonResult>'
        '<status>$status</status></GetPriceTypesJsonResponse>'
        '</soap:Body></soap:Envelope>',
        200,
        headers: {'content-type': 'text/xml; charset=utf-8'},
      ),
    );
  }

  test(
    'getPriceTables sends the exact envelope and preserves user permissions',
    () async {
      const table = {
        'Code': 1017,
        'Name': 'Clube',
        'AllowsOffer': false,
        'MinimumQuantity': 2.5,
        'UserCanChange': true,
      };
      respond('seller&amp;1', status: 'OK', tables: [table]);
      respond(
        'seller-2',
        status: 'OK',
        tables: [
          {...table, 'UserCanChange': false},
        ],
      );

      final editable = await datasource.getPriceTables(
        workingUrl: workingUrl,
        crossIdentity: 'seller&1',
        enterpriseCode: 42,
      );
      final restricted = await datasource.getPriceTables(
        workingUrl: workingUrl,
        crossIdentity: 'seller-2',
        enterpriseCode: 42,
      );

      expect(editable.single.toJson(), table);
      expect(restricted.where((table) => table.userCanChange), isEmpty);
      expect(restricted.single.code, 1017);
    },
  );

  test('getPriceTables accepts an empty result after OK', () async {
    respond('seller-1', status: 'OK', tables: []);
    expect(
      await datasource.getPriceTables(
        workingUrl: workingUrl,
        crossIdentity: 'seller-1',
        enterpriseCode: 42,
      ),
      isEmpty,
    );
  });

  test(
    'getPriceTables preserves a rejected CCS status for the error dialog',
    () async {
      const status = 'Usuário sem permissão para consultar as tabelas';
      respond('seller-1', status: status, tables: []);
      await expectLater(
        datasource.getPriceTables(
          workingUrl: workingUrl,
          crossIdentity: 'seller-1',
          enterpriseCode: 42,
        ),
        throwsA(
          isA<BsError>().having(parseErrorMessage, 'display message', status),
        ),
      );
    },
  );
}
