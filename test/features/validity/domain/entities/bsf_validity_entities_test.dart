import 'package:celta_inventario/features/validity/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import 'entities.dart';

void main() {
  test('Brasília changes day at 03:00 UTC regardless of device time', () {
    final row = ValidityEntityFactory.makeInsert();
    final beforeMidnight = brasiliaToday(
      now: DateTime.parse('2026-12-04T11:59:00+09:00'),
    );
    final midnight = brasiliaToday(now: DateTime.utc(2026, 12, 4, 3));

    expect(beforeMidnight, DateTime(2026, 12, 3));
    expect(midnight, DateTime(2026, 12, 4));
    expect(row.isValidFor(beforeMidnight), isTrue);
    expect(row.isValidFor(midnight), isFalse);
  });

  test('an earlier time on the same calendar day is valid', () {
    final row = ValidityEntityFactory.makeInsert();
    expect(row.isValidFor(DateTime.utc(2026, 12, 3, 23)), isTrue);
  });

  test('records distinguish two packings of the same product', () {
    final bottle = ValidityEntityFactory.makeRecord();
    final casePack = ValidityEntityFactory.makeRecord(packingCode: 9);

    expect(bottle, ValidityEntityFactory.makeRecord());
    expect(bottle.product.code, casePack.product.code);
    expect(bottle.product, isNot(casePack.product));
    expect(bottle, isNot(casePack));
    expect(bottle.quantity, 0.125);
  });

  test('insertion accepts a fractional quantity today or later', () {
    final today = ValidityEntityFactory.makeDate();

    expect(
      ValidityEntityFactory.makeInsert(),
      ValidityEntityFactory.makeInsert(),
    );
    expect(ValidityEntityFactory.makeInsert().isValidFor(today), isTrue);
    expect(ValidityEntityFactory.makeInsert(day: 4).isValidFor(today), isTrue);
    expect(ValidityEntityFactory.makeInsert(day: 2).isValidFor(today), isFalse);

    for (final quantity in [0.0, -0.125, double.nan, double.infinity]) {
      expect(
        ValidityEntityFactory.makeInsert(quantity: quantity).isValidFor(today),
        isFalse,
      );
    }
  });

  test('update corrects an expired record by its validity code', () {
    final today = ValidityEntityFactory.makeDate();
    final expired = ValidityEntityFactory.makeRecord();
    final update = ValidityEntityFactory.makeUpdate(record: expired);

    expect(expired.validityDate.compareTo(today), lessThan(0));
    expect(update.code, expired.code);
    expect(update, ValidityEntityFactory.makeUpdate(record: expired));
    expect(update.isValidFor(today), isTrue);
    expect(
      ValidityEntityFactory.makeUpdate(
        record: expired,
        day: 2,
      ).isValidFor(today),
      isFalse,
    );
    expect(
      ValidityEntityFactory.makeUpdate(
        record: expired,
        quantity: 0,
      ).isValidFor(today),
      isFalse,
    );
  });

  test('same-day search retains an immutable list of packing codes', () {
    final packingCodes = [8, 9];
    final search = ValidityEntityFactory.makeSearch(packingCodes);
    packingCodes.clear();

    expect(search, ValidityEntityFactory.makeSearch([8, 9]));
    expect(search.initialValidityDate, search.finalValidityDate);
    expect(search.productPackingCodes, [8, 9]);
    expect(() => search.productPackingCodes!.clear(), throwsUnsupportedError);
  });

  test('group deletion identity includes the enterprise and packing', () {
    final deletion = ValidityEntityFactory.makeDeletion();

    expect(deletion, ValidityEntityFactory.makeDeletion());
    expect(
      deletion,
      isNot(ValidityEntityFactory.makeDeletion(enterpriseCode: 26)),
    );
    expect(deletion, isNot(ValidityEntityFactory.makeDeletion(packingCode: 9)));
  });
}
