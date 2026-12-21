import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../domain/entities/payment_change/payment_change_context_factory.dart';
import '../../domain/entities/payment_change/payment_change_entity_factory.dart';

void main() {
  test('review matches a surviving installment after its index changes', () {
    final first = PaymentChangeEntityFactory.makePortion(
      id: 41,
      allocations: [PaymentChangeEntityFactory.makeAllocation(methodId: 3)],
    );
    final second = PaymentChangeEntityFactory.makePortion(
      id: 42,
      allocations: [PaymentChangeEntityFactory.makeAllocation(methodId: 9)],
    );
    final before = PaymentChangeEntityFactory.makeGroup(
      portions: [first, second],
    );
    final after = PaymentChangeEntityFactory.makeGroup(portions: [second]);

    expect(PaymentReview.methodChanged(before, after, 0), isFalse);
  });

  final cash = PaymentChangeContextFactory.makeMethod();
  final covenant = PaymentChangeContextFactory.makeMethod(
    id: 8,
    action: 'Covenant',
  );
  final fiscal = PaymentChangeEntityFactory.makeGroup(defaultMethodId: cash.id);
  final other = PaymentChangeEntityFactory.makeGroup(
    representation: PaymentChangeRepresentation.nonFiscal,
    defaultMethodId: covenant.id,
    portions: [
      PaymentChangeEntityFactory.makePortion(
        allocations: [
          PaymentChangeEntityFactory.makeAllocation(
            methodId: cash.id,
            amountCents: 3000,
          ),
        ],
      ),
    ],
  );
  final original = PaymentChangeContextFactory.makeEligible(
    defaultMethods: [cash, covenant],
    installmentMethods: [cash, covenant],
    groups: [fiscal, other],
  );

  test(
    'review counts the explicit covenant split and only the default remainder across groups',
    () {
      final review = PaymentReview.original(original);
      expect(review.covenantCents, 2190 + 1190);
      expect(review.hasInvalidMethods, isFalse);
    },
  );

  test(
    'review counts an inherited default once and does not subtract change twice',
    () {
      final group = PaymentChangeEntityFactory.makeGroup(
        defaultMethodId: covenant.id,
        portions: [
          PaymentChangeEntityFactory.makePortion(allocations: []),
          PaymentChangeEntityFactory.makePortion(
            changeCents: 10,
            allocations: [
              PaymentChangeEntityFactory.makeAllocation(
                methodId: cash.id,
                amountCents: 4200,
              ),
            ],
          ),
        ],
      );
      final review = PaymentReview(
        original,
        PaymentChangeEntityFactory.makeDraft(groups: [group]),
      );
      expect(review.covenantCents, 4190);
      expect(review.hasInvalidMethods, isFalse);
    },
  );

  test(
    'review rejects an unavailable split, an unavailable default and an uncovered remainder',
    () {
      final restricted = PaymentChangeContextFactory.makeEligible(
        defaultMethods: [cash],
        installmentMethods: [cash],
      );
      for (final group in [
        fiscal,
        other,
        PaymentChangeEntityFactory.makeGroup(
          portions: [PaymentChangeEntityFactory.makePortion(allocations: [])],
        ),
      ]) {
        final review = PaymentReview(
          restricted,
          PaymentChangeEntityFactory.makeDraft(groups: [group]),
        );
        expect(review.hasInvalidMethods, isTrue);
      }
    },
  );
}
