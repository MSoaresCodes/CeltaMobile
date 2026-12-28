import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/pages/payment_change/components/components.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('customer block shows the ERP description when provided', () {
    final json = {
      'enterpriseId': 3,
      'movementId': 701,
      'eligible': false,
      'reason': 'CustomerSaleBlocked',
    };
    final blocked = PaymentChangeContextModel.fromJson(json).toEntity();
    expect(
      defaultLocalizations.paymentContextFeedback(blocked),
      defaultLocalizations.paymentCustomerSaleBlocked,
    );
    final detailed = PaymentChangeContextModel.fromJson({
      ...json,
      'saleBlockDescription': ' BLOQUEIO POR ATRASO ',
    }).toEntity();
    expect(
      defaultLocalizations.paymentContextFeedback(detailed),
      defaultLocalizations.paymentCustomerSaleBlockedReason(
        'BLOQUEIO POR ATRASO',
      ),
    );
  });
  for (final locale in AppLocalizations.supportedLocales) {
    test('blocked payments explain each known reason in $locale', () {
      final l10n = lookupAppLocalizations(locale);
      final messages = <String>{};
      for (final reason in PaymentChangeBlockReason.values) {
        final context = PaymentChangeContextModel.fromJson({
          'enterpriseId': 1,
          'movementId': 2,
          'eligible': false,
          'reason': reason == PaymentChangeBlockReason.unknown
              ? 'FutureReason'
              : reason.wireValue,
        }).toEntity();
        final message = l10n.paymentFeedback(context.reason);
        if (reason == PaymentChangeBlockReason.unknown) {
          expect(message, l10n.salePaymentsReadOnly);
          continue;
        }
        expect(message, isNot(l10n.salePaymentsReadOnly), reason: reason.name);
        expect(message, isNot(l10n.paymentFailure), reason: reason.name);
        expect(messages.add(message), isTrue, reason: reason.name);
      }
    });
  }
}
