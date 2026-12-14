import 'package:celta_inventario/features/adjust_sale_price/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/adjust_sale_price/presentation/pages/components/components.dart';
import 'package:celta_inventario/localization/generated/generated.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../mocks/mocks.dart';

void main() {
  testWidgets('shows the custom-table schedule label from CCS', (tester) async {
    const enterpriseCode = 42;
    const label = 'Oferta Clube';
    final packing = EntityFactory.makeProductEntity();
    final schedule = EntityFactory.makePriceScheduleEntity(
      priceTypeString: label,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          priceSchedulesStateControllerProvider(
            enterpriseCode,
            packing.PLU!,
          ).overrideWith(() => FakePriceSchedulesStateController([schedule])),
        ],
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CustomScrollView(
              slivers: [
                PriceSchedules(
                  enterpriseCode: enterpriseCode,
                  product: packing,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(label, findRichText: true), findsOneWidget);
  });
}
