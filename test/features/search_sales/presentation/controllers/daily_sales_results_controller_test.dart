import 'dart:async';

import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/exceptions/exceptions.dart';
import 'package:celta_inventario/features/search_sales/data/models/models.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../data/sale_movement_test_factory.dart';

SaleMovementEntity makePage(int page) => SaleMovementModel.fromJson({
  'totalRecords': 2,
  'recordsByPage': 1,
  'recordsOnThisPage': 1,
  'totalPages': 2,
  'actualPage': page,
  'collection': [
    {'id': page, 'enterpriseId': 42, 'documentNumber': '00$page'},
  ],
}).toEntity();

void main() {
  test('rejects a nonempty first response from a different page', () async {
    final query = SaleMovementQuery.daily(
      enterpriseId: 42,
      billingDay: DateTime(2026, 12, 14),
    );
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [dailySalesProvider(query).overrideWith((ref) => makePage(2))],
    );
    await expectLater(
      container.read(dailySalesResultsControllerProvider(query).future),
      throwsA(
        isA<AppException>().having(
          (error) => error.failure,
          'failure',
          CoreFailure.salesPageMismatch,
        ),
      ),
    );
  });

  test('refresh discards an additional page that completes late', () async {
    final day = DateTime(2026, 12, 14);
    final query = SaleMovementQuery.daily(enterpriseId: 42, billingDay: day);
    final next = SaleMovementQuery.daily(
      enterpriseId: 42,
      billingDay: day,
      page: 2,
    );
    final pendingPage = Completer<SaleMovementEntity>();
    var firstPageRequests = 0;
    final container = ProviderContainer(
      overrides: [
        dailySalesProvider(query).overrideWith((ref) {
          firstPageRequests++;
          return makePage(1);
        }),
        dailySalesProvider(next).overrideWith((ref) => pendingPage.future),
      ],
    );
    addTearDown(container.dispose);
    final provider = dailySalesResultsControllerProvider(query);
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    await container.read(provider.future);

    final load = container.read(provider.notifier).loadMore();
    expect(container.read(provider).requireValue.isLoadingMore, isTrue);
    container.invalidate(dailySalesProvider(query));
    await container.read(provider.future);
    pendingPage.complete(makePage(2));
    await load;

    final refreshed = container.read(provider).requireValue;
    expect(firstPageRequests, 2);
    expect(refreshed.items.single.id, 1);
    expect(refreshed.isLoadingMore, isFalse);
  });

  test(
    'loadMore keeps the coupon filter and appends rows on explicit retry',
    () async {
      final day = DateTime(2026, 12, 14);
      final query = SaleMovementQuery.daily(
        enterpriseId: 42,
        billingDay: day,
        documentNumber: '00123',
      );
      final next = SaleMovementQuery.daily(
        enterpriseId: 42,
        billingDay: day,
        page: 2,
        documentNumber: '00123',
      );
      var requests = 0;
      final container = ProviderContainer(
        overrides: [
          dailySalesProvider(query).overrideWith((ref) => makePage(1)),
          dailySalesProvider(next).overrideWith((ref) {
            if (++requests == 1) throw StateError('Connection failed');
            return makePage(2);
          }),
        ],
      );
      addTearDown(container.dispose);
      final provider = dailySalesResultsControllerProvider(query);
      final listener = container.listen(provider, (_, _) {});
      addTearDown(listener.close);
      await container.read(provider.future);
      final controller = container.read(provider.notifier);

      await controller.loadMore();
      final failed = container.read(provider).requireValue;
      expect(failed.items.single.id, 1);
      expect(failed.loadMoreFailed, isTrue);
      expect(failed.loadMoreError, isA<StateError>());
      await controller.loadMore();
      expect(requests, 1);

      await controller.loadMore(retry: true);
      final loaded = container.read(provider).requireValue;
      expect(loaded.items.map((item) => item.id), [1, 2]);
      expect(loaded.loadMoreFailed, isFalse);
      expect(requests, 2);
    },
  );
  for (final fail in [false, true]) {
    test(
      'updateSale preserves filtered pagination with failure=$fail',
      () async {
        final day = DateTime(2026, 12, 14);
        SaleMovementQuery filtered(int page) => SaleMovementQuery.daily(
          enterpriseId: 42,
          billingDay: day,
          page: page,
          cancelled: true,
          documentNumber: '001',
        );
        final pending = Completer<SaleMovementEntity>();
        final container = ProviderContainer.test(
          overrides: [
            dailySalesProvider(filtered(1)).overrideWith((ref) => makePage(1)),
            dailySalesProvider(
              filtered(2),
            ).overrideWith((ref) => pending.future),
          ],
        );
        final provider = dailySalesResultsControllerProvider(filtered(1));
        container.listen(provider, (_, _) {});
        await container.read(provider.future);
        final load = container.read(provider.notifier).loadMore();
        final controller = container.read(provider.notifier);
        final changed = SaleMovementTestFactory.makeDetailsItem(
          id: 1,
          enterpriseId: 42,
        );
        controller.updateSale(changed);
        controller.updateSale(SaleMovementTestFactory.makeDetailsItem(id: 1));
        expect(container.read(provider).requireValue.isLoadingMore, isTrue);
        expect(
          container.read(provider).requireValue.items.single,
          same(changed),
        );
        if (fail) {
          pending.completeError(StateError('offline'));
        } else {
          pending.complete(makePage(2));
        }
        await load;
        final loaded = container.read(provider).requireValue;
        expect(loaded.loadMoreFailed, fail);
        expect(loaded.actualPage, fail ? 1 : 2);
        expect(loaded.items.first, same(changed));
        final replacement = SaleMovementTestFactory.makeDetailsItem(
          id: 1,
          enterpriseId: 42,
          totalLiquid: 90,
        );
        controller.updateSale(replacement);
        final latest = container.read(provider).requireValue;
        expect(latest.items.first, same(replacement));
        expect(latest.items.length, fail ? 1 : 2);
        expect(latest.loadMoreError, same(loaded.loadMoreError));
      },
    );
  }
}
