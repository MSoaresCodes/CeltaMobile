import 'package:flutter_test/flutter_test.dart';

import '../../data/sale_movement_test_factory.dart';

void main() {
  test('details queries distinguish movements with the same coupon', () {
    final first = SaleMovementTestFactory.makeDetailsQuery(movementId: 701);
    final second = SaleMovementTestFactory.makeDetailsQuery(movementId: 702);

    expect(first, isNot(second));
    expect(first, SaleMovementTestFactory.makeDetailsQuery(movementId: 701));
  });

  test('legacy details queries accept a missing movement ID', () {
    final query = SaleMovementTestFactory.makeDetailsQuery();

    expect(query.movementId, isNull);
    expect(query.includesDetails, isTrue);
    expect(query, SaleMovementTestFactory.makeDetailsQuery());
    expect(
      query,
      isNot(SaleMovementTestFactory.makeDetailsQuery(movementId: 701)),
    );
  });

  test('daily queries retain their filters and page without a movement ID', () {
    final query = SaleMovementTestFactory.makeDailyQuery();

    expect(query.movementId, isNull);
    expect(query.includesDetails, isFalse);
    expect(query.cancelled, isTrue);
    expect(query.documentNumber, '123');
    expect(query, SaleMovementTestFactory.makeDailyQuery());
    expect(query, isNot(SaleMovementTestFactory.makeDailyQuery(page: 2)));
  });
}
