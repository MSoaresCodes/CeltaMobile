import 'package:celta_inventario/features/adjust_cost/presentation/controllers/controllers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../mocks/product_search_harness.dart';

void main() {
  final selection = selectedCostProductControllerProvider(
    ProductSearchHarness.key,
  );
  late ProductSearchHarness h;
  setUp(() {
    h = ProductSearchHarness();
    addTearDown(h.container.dispose);
    h.container.listen(selection, (_, _) {});
  });

  test(
    'build starts without a selection and toggle selects or collapses a row',
    () {
      final controller = h.container.read(selection.notifier);
      expect(h.container.read(selection), isNull);
      controller.toggle('first');
      expect(h.container.read(selection), 'first');
      controller.toggle('second');
      expect(h.container.read(selection), 'second');
      controller.toggle('second');
      expect(h.container.read(selection), isNull);
    },
  );

  test(
    'appending a page keeps the selected row and a refresh closes it',
    () async {
      await h.start(more: true);
      final key = h.state.products.single.rowKey;
      h.container.read(selection.notifier).toggle(key);
      final next = h.controller.nextPage();
      await h.tick();
      h.pages.last.complete(h.page(number: 2, rows: [h.row(key: 'second')]));
      await next;
      expect(h.container.read(selection), key);
      final refresh = h.controller.refresh();
      await h.tick();
      expect(h.container.read(selection), isNull);
      h.pages.last.complete(h.page());
      await refresh;
    },
  );
}
