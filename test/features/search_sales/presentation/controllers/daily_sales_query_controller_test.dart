import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final billingDay = DateTime(2026, 12, 15);
  final provider = dailySalesQueryControllerProvider(42);

  test('starts without a submitted query', () {
    final container = ProviderContainer.test();

    expect(container.read(provider), isNull);
  });

  test('search submits the selected filters and trims the coupon', () {
    final container = ProviderContainer.test();

    container
        .read(provider.notifier)
        .search(
          billingDay: billingDay,
          cancelled: true,
          couponNumber: ' 00123 ',
        );

    final query = container.read(provider)!;
    expect(query.enterpriseId, 42);
    expect(query.billingDay, billingDay);
    expect(query.cancelled, isTrue);
    expect(query.documentNumber, '00123');
    expect(query.includesDetails, isFalse);
    expect(query.page, 1);
  });

  test('search clears the submitted coupon when the input is blank', () {
    final container = ProviderContainer.test();
    final controller = container.read(provider.notifier);
    controller.search(
      billingDay: billingDay,
      cancelled: false,
      couponNumber: '00123',
    );

    controller.search(
      billingDay: billingDay,
      cancelled: false,
      couponNumber: ' ',
    );

    expect(container.read(provider)?.documentNumber, isNull);
  });
}
