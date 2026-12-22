import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../payment_change_context_factory.dart';

void main() {
  test('replacement options participate in context equality', () {
    final options = PaymentChangeContextFactory.makeReplacementOptions();
    final withOptions = PaymentChangeContextFactory.makeEligible(
      replacementOptions: options,
    );

    expect(
      PaymentChangeContextFactory.makeBlocked().replacementOptions,
      isNull,
    );
    expect(
      withOptions,
      isNot(
        PaymentChangeContextFactory.makeEligible(
          replacementOptions:
              PaymentChangeContextFactory.makeReplacementOptions(
                manualConditionId: 24,
              ),
        ),
      ),
    );
    expect(
      withOptions,
      PaymentChangeContextFactory.makeEligible(
        replacementOptions:
            PaymentChangeContextFactory.makeReplacementOptions(),
      ),
    );
  });

  test('requires distinct positive IDs and no unavailability reason', () {
    final valid = PaymentChangeContextFactory.makeReplacementOptions();

    expect(valid.hasVerifiedConditions, isTrue);
    for (final (atSight, manual) in [
      (null, 23),
      (18, null),
      (0, 23),
      (18, -1),
      (18, 18),
    ]) {
      final options = PaymentChangeContextFactory.makeReplacementOptions(
        atSightConditionId: atSight,
        manualConditionId: manual,
      );
      expect(options.hasVerifiedConditions, isFalse);
    }

    const reason = PaymentChangeBlockReason.missingReadSaleCondition;
    final blocked = PaymentChangeContextFactory.makeBlocked(
      reason: reason,
      replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
        unavailableReason: reason,
      ),
    );
    expect(blocked.replacementOptions?.unavailableReason, reason);
    expect(blocked.replacementOptions?.hasVerifiedConditions, isFalse);
  });

  test(
    'method eligibility is immutable and separate for each representation',
    () {
      final fiscalManualMethods = [5, 67];
      final fiscal = PaymentChangeContextFactory.makeReplacementMethods(
        manualMethodIds: fiscalManualMethods,
      );
      final nonFiscal = PaymentChangeContextFactory.makeReplacementMethods(
        representation: PaymentChangeRepresentation.nonFiscal,
        atSightMethodIds: [19],
        manualMethodIds: const [],
      );
      final groups = [fiscal, nonFiscal];
      final options = PaymentChangeContextFactory.makeReplacementOptions(
        groups: groups,
      );

      fiscalManualMethods.clear();
      groups.clear();

      expect(options.groups, [fiscal, nonFiscal]);
      expect(fiscal.manualMethodIds, [5, 67]);
      expect(nonFiscal.atSightMethodIds, [19]);
      expect(nonFiscal.manualMethodIds, isEmpty);
      expect(() => options.groups.clear(), throwsUnsupportedError);
      expect(() => fiscal.manualMethodIds.clear(), throwsUnsupportedError);
      expect(fiscal, PaymentChangeContextFactory.makeReplacementMethods());
      expect(
        options,
        isNot(PaymentChangeContextFactory.makeReplacementOptions()),
      );
    },
  );
}
