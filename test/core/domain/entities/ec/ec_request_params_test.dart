import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../../../features/search_sales/data/sale_movement_test_factory.dart';

void main() {
  const identity = '«test»\r\n+/=';
  final params = SaleMovementTestFactory.makeRequestParams(
    crossIdentity: identity,
  );
  const commerce = {'user': 'test-user', 'accessKey': 'test-key'};

  test('the Cross identity stays out of the body and debug output', () {
    expect(params.toMap(), {'ActualPage': 1, 'RecordsByPage': 50});
    expect(params.toString(), isNot(contains(identity)));
  });

  test('headers automatically preserve encrypted XML as an ASCII value', () {
    final headers = params.toHeaders();
    final encoded = headers.remove('crossIdentity')!;
    expect(headers, commerce);
    expect(utf8.decode(base64Decode(encoded)), identity);
    expect(encoded, isNot(contains('\n')));
  });

  test('an absent or empty Cross identity is omitted', () {
    for (final value in [null, '']) {
      final request = SaleMovementTestFactory.makeRequestParams(
        crossIdentity: value,
      );
      expect(request.toHeaders(), commerce);
    }
  });
}
