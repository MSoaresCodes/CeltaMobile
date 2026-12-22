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

  test('preserves the server reason when replacement is unavailable', () {
    const reason = PaymentChangeBlockReason.missingReadSaleCondition;
    final blocked = PaymentChangeContextFactory.makeBlocked(
      reason: reason,
      replacementOptions: PaymentChangeContextFactory.makeReplacementOptions(
        unavailableReason: reason,
      ),
    );
    expect(blocked.replacementOptions?.unavailableReason, reason);
  });

  test(
    'method eligibility is immutable and separate for each representation',
    () {
      final fiscalManualMethods = [
        PaymentChangeContextFactory.makeReplacementMethod(5, 'PIX'),
        PaymentChangeContextFactory.makeReplacementMethod(67, 'Boleto'),
      ];
      final fiscal = PaymentChangeContextFactory.makeReplacementMethods(
        manualMethods: fiscalManualMethods,
      );
      final nonFiscal = PaymentChangeContextFactory.makeReplacementMethods(
        representation: PaymentChangeRepresentation.nonFiscal,
        atSightMethods: [
          PaymentChangeContextFactory.makeReplacementMethod(19, 'Check'),
        ],
        manualMethods: [],
      );
      final groups = [fiscal, nonFiscal];
      final options = PaymentChangeContextFactory.makeReplacementOptions(
        groups: groups,
      );

      fiscalManualMethods.clear();
      groups.clear();

      expect(options.groups, [fiscal, nonFiscal]);
      expect(fiscal.manualMethods, [
        PaymentChangeContextFactory.makeReplacementMethod(5, 'PIX'),
        PaymentChangeContextFactory.makeReplacementMethod(67, 'Boleto'),
      ]);
      expect(nonFiscal.atSightMethods, [
        PaymentChangeContextFactory.makeReplacementMethod(19, 'Check'),
      ]);
      expect(nonFiscal.manualMethods, isEmpty);
      expect(() => options.groups.clear(), throwsUnsupportedError);
      expect(() => fiscal.manualMethods.clear(), throwsUnsupportedError);
      expect(fiscal, PaymentChangeContextFactory.makeReplacementMethods());
      expect(
        options,
        isNot(PaymentChangeContextFactory.makeReplacementOptions()),
      );
    },
  );
}
