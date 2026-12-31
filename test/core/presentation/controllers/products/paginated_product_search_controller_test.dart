import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/providers/products/products.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../mocks/product_search_harness.dart';

void main() {
  late ProductSearchHarness h;
  setUp(() {
    h = ProductSearchHarness();
    addTearDown(h.container.dispose);
  });

  test(
    'search discards the previous criteria and deduplicates in-flight searches',
    () async {
      final old = h.controller.search(ProductSearchHarness.query);
      await h.tick();
      final latest = h.controller.search(ProductSearchHarness.other);
      await h.controller.search(ProductSearchHarness.other);
      await h.tick();
      expect(h.usage.lastUsageType, UsageType.searchProducts);
      expect(h.numbers, [1, 1]);
      h.pages.last.complete(h.page(rows: []));
      await latest;
      h.pages.first.complete(h.page());
      await old;
      expect(h.state.products, isEmpty);
      expect(h.state.criteria, ProductSearchHarness.other);
    },
  );
  test(
    'nextPage merges by row key, preserves edits and selects only complete singles',
    () async {
      await h.start(more: true);
      expect(h.state.singleMatch, isNull);
      final pending = h.controller.nextPage();
      await h.controller.nextPage();
      await h.tick();
      h.controller.updateProduct(h.row(price: 7));
      h.pages.last.complete(
        h.page(
          number: 2,
          rows: [
            h.row(),
            h.row(key: 'second'),
          ],
        ),
      );
      await pending;
      await h.controller.nextPage();
      expect(h.numbers, [1, 2]);
      expect(h.state.products, [h.row(price: 7), h.row(key: 'second')]);
      expect(h.state.singleMatch, isNull);
      expect(h.details, isEmpty);
    },
  );
  test(
    'nextPage appends restricted rows without restarting the search',
    () async {
      await h.start(more: true);
      final pending = h.controller.nextPage();
      await h.tick();
      final restricted = h.row(key: 'second', denied: true);
      h.pages.last.complete(
        h.page(
          number: 2,
          rows: [restricted],
          permissions: restricted.permissions,
        ),
      );
      await h.tick();
      expect(h.numbers, [1, 2]);
      await pending;
      expect(h.state.products, [h.row(), restricted]);
      expect(h.state.permissions, restricted.permissions);
    },
  );
  test('retry repeats failed page without losing existing rows', () async {
    await h.start(more: true);
    final pending = h.controller.nextPage();
    await h.tick();
    h.pages.last.completeError(HttpError.serverError());
    await pending;
    expect(h.state.lastPage, 1);
    expect(h.state.products, [h.row()]);
    expect(h.state.incrementalError, isA<HttpError>());
    final retry = h.controller.retry();
    await h.tick();
    h.pages.last.complete(h.page(number: 2, rows: []));
    await retry;
    expect(h.numbers, [1, 2, 2]);
    expect(h.state.lastPage, 2);
    expect(h.state.error, isNull);
  });
  test(
    'refresh replaces the entire locally updated row with the server row',
    () async {
      await h.start();
      expect(h.state.singleMatch, h.row());
      final edited = h.row(price: 4);
      h.controller.updateProduct(edited);
      expect(h.state.products.single, same(edited));
      final pending = h.controller.refresh();
      expect(h.state.isRefreshing, isTrue);
      expect(h.state.products.single.retailPracticedPrice, 4);
      await h.tick();
      final server = h.row(price: 9);
      h.pages.last.complete(h.page(total: 2, more: true, rows: [server]));
      await pending;
      expect(h.state.totalRecords, 2);
      expect(h.state.singleMatch, isNull);
      expect(h.state.products.single, same(server));
      expect(h.details, isEmpty);
    },
  );
  test('refresh removes edits when row permissions change', () async {
    await h.start();
    h.controller.updateProduct(h.row(price: 7));
    final pending = h.controller.refresh();
    await h.tick();
    h.pages.last.complete(h.page(rows: [h.row(denied: true)]));
    await pending;
    expect(h.state.products, [h.row(denied: true)]);
  });
  test(
    'clear cancels late results and session invalidation resets loaded rows',
    () async {
      final pending = h.controller.search(ProductSearchHarness.query);
      await h.tick();
      h.controller.clear();
      h.pages.last.complete(h.page());
      await pending;
      expect(h.state.criteria, isNull);
      await h.start();
      h.container.invalidate(productSearchRequestParamsProvider());
      await h.tick();
      expect(h.state.products, isEmpty);
    },
  );
  test('nextPage drops all data when access is denied', () async {
    await h.start(more: true);
    final pending = h.controller.nextPage();
    await h.tick();
    h.pages.last.completeError(HttpError.forbidden());
    await pending;
    expect(h.state.products, isEmpty);
    expect(h.state.failedPage, 1);
  });
}
