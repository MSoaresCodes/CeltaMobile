import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/presentation/models/models.dart';

import 'package:flutter_test/flutter_test.dart';
import '../../../../mocks/product_search_harness.dart';
import '../../../../mocks/product_search_factory.dart';

void main() {
  late ProductSearchHarness h;
  late void Function() stopListening;
  setUp(() {
    h = ProductSearchHarness();
    addTearDown(h.container.dispose);
  });

  setUp(() async {
    await h.start(more: true);
    stopListening = h.container.listen(h.info, (_, _) {}).close;
  });
  test(
    'loading before the modal listens keeps a single request alive',
    () async {
      stopListening();
      h.container.invalidate(h.info);
      await h.tick();
      final pending = h.dialog.load();
      await h.tick();
      expect(h.container.exists(h.info), isTrue);
      final modal = h.container.listen(h.info, (_, _) {});
      h.details.single.complete(ProductSearchFactory.details());
      await pending;
      expect(h.result.value, isNotNull);
      modal.close();
    },
  );
  test('details expire shortly after the last listener leaves', () async {
    final pending = h.dialog.load();
    await h.tick();
    h.details.single.complete(ProductSearchFactory.details());
    await pending;
    expect(h.result.value, isNotNull);
    stopListening();
    await h.tick();
    expect(h.container.exists(h.info), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 2100));
    await h.tick();
    expect(h.container.exists(h.info), isFalse);
    expect(h.state.products, isNotEmpty);
  });
  test(
    'adapter authorization failures stay in the modal and preserve the list',
    () async {
      for (final failure in [HttpError.unauthorized, HttpError.forbidden]) {
        final pending = h.dialog.load();
        await h.tick();
        h.details.last.completeError(failure);
        await pending;
        expect(ProductSearchState.accessDenied(h.result.error!), isTrue);
        expect(h.state.products, [h.row()]);
      }
    },
  );
  test(
    'load is explicit and deduplicates taps without changing the list',
    () async {
      final initial = h.state;
      expect(h.details, isEmpty);
      final pending = h.dialog.load();
      await h.dialog.load();
      await h.tick();
      expect(h.details, hasLength(1));
      final data = ProductSearchFactory.details().toEntity();
      h.details.single.complete(data);
      await pending;
      expect(h.result.value, data);
      expect(h.state, same(initial));
    },
  );
  test(
    'dismiss discards late responses and reopening loads fresh data',
    () async {
      final old = h.dialog.load();
      await h.tick();
      h.dialog.dismiss();
      final next = h.dialog.load();
      await h.tick();
      h.details.first.complete(ProductSearchFactory.details());
      await old;
      expect(h.result.isLoading, isTrue);
      h.details.last.complete(ProductSearchFactory.details());
      await next;
      expect(h.details, hasLength(2));
      expect(h.result.hasValue, isTrue);
    },
  );
  test('load can retry after failure and writes invalidate details', () async {
    final pending = h.dialog.load();
    await h.tick();
    h.details.single.completeError(HttpError.serverError());
    await pending;
    expect(h.result.hasError, isTrue);
    final retry = h.dialog.load();
    await h.tick();
    h.details.last.complete(ProductSearchFactory.details());
    await retry;
    expect(h.result.value, isNotNull);
    h.controller.updateProduct(h.row(price: 8));
    expect(h.result.value, isNull);
    expect(h.state.products.single.retailPracticedPrice, 8);
  });
  test('load ignores a stale response after clear', () async {
    final pending = h.dialog.load();
    await h.tick();
    h.controller.clear();
    h.details.single.complete(ProductSearchFactory.details());
    await pending;
    expect(h.result.value, isNull);
  });
  test('forbidden details stay local and preserve the product list', () async {
    final pending = h.dialog.load();
    await h.tick();
    h.details.single.completeError(HttpError.forbidden());
    await pending;
    expect(h.state.products, [h.row()]);
    expect(h.result.error, isA<HttpError>());
    expect(h.result.value, isNull);
  });
}
