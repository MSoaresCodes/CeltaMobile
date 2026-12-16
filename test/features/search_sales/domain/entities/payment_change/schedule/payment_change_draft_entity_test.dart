import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../payment_change_entity_factory.dart';

void main() {
  test('a replacement draft preserves both original groups independently', () {
    final fiscal = PaymentChangeEntityFactory.makeGroup();
    final nonFiscal = PaymentChangeEntityFactory.makeGroup(
      representation: PaymentChangeRepresentation.nonFiscal,
    );
    final groups = [fiscal, nonFiscal];
    final original = PaymentChangeEntityFactory.makeDraft(groups: groups);
    groups[0] = PaymentChangeEntityFactory.makeGroup(defaultMethodId: 8);
    groups[1] = PaymentChangeEntityFactory.makeGroup(
      representation: PaymentChangeRepresentation.nonFiscal,
      defaultMethodId: 8,
    );
    final replacement = PaymentChangeEntityFactory.makeDraft(groups: groups);

    expect(original.groups, [fiscal, nonFiscal]);
    expect(replacement.groups, groups);
    expect(original, isNot(replacement));
    expect(
      original,
      PaymentChangeEntityFactory.makeDraft(groups: [fiscal, nonFiscal]),
    );
    expect(original.groups.clear, throwsUnsupportedError);
  });
}
