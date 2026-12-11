import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../mocks/entity_factory.dart';

const resolver = SaleRequestPriceTypeResolver();
const retail = 1;
const wholesale = 2;
const ecommerce = 3;
const caseTable = 10;
const bundle = 11;

const active = SaleRequestPriceTable(
  isActiveForStore: true,
  isAllowedToUser: true,
  fallbackCode: null,
);
const toRetail = SaleRequestPriceTable(
  isActiveForStore: true,
  isAllowedToUser: true,
  fallbackCode: retail,
);
const catalog = {
  retail: active,
  wholesale: toRetail,
  ecommerce: toRetail,
  caseTable: toRetail,
  bundle: toRetail,
};

BSFProductPriceTypeEntity row(
  int code,
  double price, {
  double minimum = 1,
  double? classMinimum,
  double offer = 0,
  bool allowsOffer = false,
  bool allowed = true,
}) => EntityFactory.makeBSFProductPriceTypeEntity(
  code: code,
  salePrice: price,
  effectiveMinimum: minimum,
  classMinimum: classMinimum,
  offerPrice: offer,
  allowsOffer: allowsOffer,
  allowedToUser: allowed,
);

BSFProductItemEntity line(
  double quantity,
  List<BSFProductPriceTypeEntity>? rows, {
  int packing = 201,
  int? productClass = 0,
}) => EntityFactory.makeBSFProductItemEntity().copyWith(
  productPackingCode: packing,
  classCode: productClass,
  quantity: quantity,
  priceTypes: rows,
);

void expectTable(
  SaleRequestResolvedPrice actual,
  int code,
  double price,
  int minimum,
) {
  expect(
    actual,
    SaleRequestResolvedPrice(
      source: SaleRequestPriceSource.table,
      unitPrice: price,
      priceTypeCode: code,
      minimumQuantity: minimum,
    ),
  );
}

void main() {
  final template = EntityFactory.makeBSFRequestTypeEntity().copyWith(
    unitValueType: PracticedPriceType.definedBySystem,
  );
  final standardRows = [
    row(retail, 101),
    row(wholesale, 102, minimum: 6),
    row(ecommerce, 103),
    row(caseTable, 110, minimum: 12),
    row(bundle, 111, minimum: 24),
  ];

  SaleRequestResolvedPrice resolve(
    BSFProductItemEntity item, {
    int? fixed,
    SaleRequestPriceTypeLevel? level = SaleRequestPriceTypeLevel.scale,
    Map<int, SaleRequestPriceTable>? tables = catalog,
  }) => resolver
      .resolveCart(
        items: [item],
        requestType: template.copyWith(fixedPriceTypeCode: fixed),
        level: level,
        tables: tables,
      )
      .single
      .price;

  for (final (quantity, code, price, minimum) in <(double, int, double, int)>[
    (3, retail, 101, 1),
    (8, wholesale, 102, 6),
    (11.5, wholesale, 102, 6),
    (12, caseTable, 110, 12),
    (30, bundle, 111, 24),
  ]) {
    test('uses the highest reached minimum at quantity $quantity', () {
      expectTable(resolve(line(quantity, standardRows)), code, price, minimum);
    });
  }

  test('breaks a tie by lower table code regardless of row order or price', () {
    final rows = [
      row(bundle, 90, minimum: 12),
      row(caseTable, 110, minimum: 12),
    ];
    expectTable(resolve(line(12, rows)), caseTable, 110, 12);
  });

  test('uses an inherited effective packing threshold', () {
    final rows = [row(retail, 101), row(caseTable, 110, minimum: 18)];
    expect(rows.last.minimumQuantity, isNull);
    expectTable(resolve(line(18, rows)), caseTable, 110, 18);
  });

  test('excludes inactive and restricted ladder candidates', () {
    final tables = {
      ...catalog,
      caseTable: const SaleRequestPriceTable(
        isActiveForStore: false,
        isAllowedToUser: true,
        fallbackCode: retail,
      ),
      bundle: const SaleRequestPriceTable(
        isActiveForStore: true,
        isAllowedToUser: false,
        fallbackCode: retail,
      ),
    };
    expectTable(
      resolve(line(30, standardRows), tables: tables),
      wholesale,
      102,
      6,
    );
  });

  test('fixed table bypasses the ladder even below its minimum', () {
    expectTable(
      resolve(line(1, standardRows), fixed: caseTable),
      caseTable,
      110,
      12,
    );
    expectTable(
      resolve(line(30, standardRows), fixed: ecommerce),
      ecommerce,
      103,
      1,
    );
  });

  test(
    'inactive, restricted and rowless fixed tables follow their fallback',
    () {
      for (final table in [
        const SaleRequestPriceTable(
          isActiveForStore: false,
          isAllowedToUser: true,
          fallbackCode: retail,
        ),
        const SaleRequestPriceTable(
          isActiveForStore: true,
          isAllowedToUser: false,
          fallbackCode: retail,
        ),
        toRetail,
      ]) {
        expectTable(
          resolve(
            line(30, standardRows.take(3).toList()),
            fixed: caseTable,
            tables: {...catalog, caseTable: table},
          ),
          retail,
          101,
          1,
        );
      }
    },
  );

  test('missing fixed code in a complete catalog uses columns', () {
    expect(
      resolve(line(30, standardRows), fixed: 999).source,
      SaleRequestPriceSource.columns,
    );
  });

  test('uses a positive enabled offer and ignores a disabled one', () {
    expectTable(
      resolve(
        line(12, [
          row(caseTable, -1, minimum: 12, offer: 90, allowsOffer: true),
        ]),
      ),
      caseTable,
      90,
      12,
    );
    expectTable(
      resolve(line(12, [row(caseTable, 110, minimum: 12, offer: 90)])),
      caseTable,
      110,
      12,
    );
  });

  test('reports the fallback minimum even when its threshold was not met', () {
    final rows = [
      row(wholesale, 102, minimum: 6),
      row(caseTable, 0, minimum: 3),
    ];
    final tables = {
      ...catalog,
      caseTable: const SaleRequestPriceTable(
        isActiveForStore: true,
        isAllowedToUser: true,
        fallbackCode: wholesale,
      ),
      wholesale: const SaleRequestPriceTable(
        isActiveForStore: true,
        isAllowedToUser: false,
        fallbackCode: retail,
      ),
    };
    expectTable(resolve(line(3, rows), tables: tables), wholesale, 102, 6);
  });

  test('tries the next ladder candidate after an exhausted fallback', () {
    final rows = [
      row(retail, 0),
      row(wholesale, 102, minimum: 6),
      row(caseTable, 0, minimum: 12),
      row(ecommerce, 103),
    ];
    expectTable(resolve(line(12, rows)), wholesale, 102, 6);
    expect(
      resolve(line(12, rows), fixed: caseTable).source,
      SaleRequestPriceSource.columns,
    );
  });

  test('chooses the first active base and does not try a second base', () {
    final rows = [row(retail, 0), row(ecommerce, 103), row(wholesale, 102)];
    expect(resolve(line(2, rows)).source, SaleRequestPriceSource.columns);
    final tables = {...catalog}..remove(retail);
    expectTable(resolve(line(2, rows), tables: tables), ecommerce, 103, 1);
  });

  test('aggregates a class and recalculates both lines on add or removal', () {
    final rows = [
      row(retail, 101),
      row(caseTable, 110, minimum: 50, classMinimum: 10),
    ];
    final b = line(4, rows, productClass: 30);
    final c = line(6, rows, packing: 202, productClass: 30);
    final unrelated = line(100, rows, packing: 203, productClass: 31);

    final result = resolver.resolveCart(
      items: [unrelated, b],
      requestType: template,
      level: SaleRequestPriceTypeLevel.scale,
      tables: catalog,
      change: SaleRequestQuantityChange(
        item: c,
        quantity: 6,
        addToExistingQuantity: true,
      ),
    );
    expectTable(result[1].price, caseTable, 110, 10);
    expectTable(result[2].price, caseTable, 110, 10);
    final reversed = resolver.resolveCart(
      items: [c, b],
      requestType: template,
      level: SaleRequestPriceTypeLevel.scale,
      tables: catalog,
    );
    expectTable(reversed.first.price, caseTable, 110, 10);
    expectTable(reversed.last.price, caseTable, 110, 10);

    final removed = resolver.resolveCart(
      items: [b, c],
      requestType: template,
      level: SaleRequestPriceTypeLevel.scale,
      tables: catalog,
      change: SaleRequestQuantityChange(
        item: c,
        quantity: 0,
        addToExistingQuantity: false,
      ),
    );
    expectTable(removed.single.price, retail, 101, 1);
    expect(b.quantity, 4);
  });

  test('aggregates the same packing on add and replaces its total on edit', () {
    final a = line(6, standardRows);
    final added = resolver.resolveCart(
      items: [a],
      requestType: template,
      level: SaleRequestPriceTypeLevel.scale,
      tables: catalog,
      change: SaleRequestQuantityChange(
        item: a,
        quantity: 6,
        addToExistingQuantity: true,
      ),
    );
    expect(added.single.item.quantity, 12);
    expectTable(added.single.price, caseTable, 110, 12);
    final edited = resolver.resolveCart(
      items: [a, a],
      requestType: template,
      level: SaleRequestPriceTypeLevel.scale,
      tables: catalog,
      change: SaleRequestQuantityChange(
        item: a,
        quantity: 7,
        addToExistingQuantity: false,
      ),
    );
    expect(edited.single.item.quantity, 7);
    expectTable(edited.single.price, wholesale, 102, 6);
  });

  test('class minimum 1 qualifies while packing minimum 1 alone does not', () {
    final rows = [row(retail, 101), row(wholesale, 102, classMinimum: 1)];
    expectTable(resolve(line(1, rows, productClass: 30)), wholesale, 102, 1);
    expectTable(resolve(line(1, rows)), retail, 101, 1);
  });

  test('compares fractional class minima before rounding the result up', () {
    final rows = [
      row(retail, 101),
      row(caseTable, 110, minimum: 12, classMinimum: 1.7),
    ];
    final result = resolver.resolveCart(
      items: [
        line(1, rows, productClass: 30),
        line(0.7, rows, packing: 202, productClass: 30),
      ],
      requestType: template,
      level: SaleRequestPriceTypeLevel.scale,
      tables: catalog,
    );
    expectTable(result.first.price, caseTable, 110, 2);
    expectTable(resolve(line(1.69, rows, productClass: 30)), retail, 101, 1);
    expectTable(resolve(line(12, rows, productClass: 30)), caseTable, 110, 12);
  });

  test('honors rollout level and delegates cost templates to columns', () {
    expect(
      resolve(
        line(12, standardRows),
        fixed: caseTable,
        level: SaleRequestPriceTypeLevel.shadow,
      ).source,
      SaleRequestPriceSource.columns,
    );
    expect(
      resolve(
        line(12, standardRows),
        level: SaleRequestPriceTypeLevel.indicated,
      ).source,
      SaleRequestPriceSource.columns,
    );
    expectTable(
      resolve(
        line(1, standardRows),
        fixed: caseTable,
        level: SaleRequestPriceTypeLevel.indicated,
      ),
      caseTable,
      110,
      12,
    );
    final cost = resolver.resolveCart(
      items: [line(12, standardRows)],
      requestType: template.copyWith(
        unitValueType: PracticedPriceType.operationalCost,
      ),
      level: null,
    );
    expect(cost.single.price.source, SaleRequestPriceSource.columns);
  });

  test('uses directly proven rows and returns pending for missing inputs', () {
    expectTable(
      resolve(line(12, standardRows), tables: null),
      caseTable,
      110,
      12,
    );
    expectTable(resolve(line(1, standardRows), tables: null), retail, 101, 1);
    expect(resolve(line(12, null)).source, SaleRequestPriceSource.pending);
    expect(
      resolve(line(12, standardRows), level: null).source,
      SaleRequestPriceSource.pending,
    );
    expect(
      resolve(line(12, [row(caseTable, 0, minimum: 12)]), tables: null).source,
      SaleRequestPriceSource.pending,
    );
    expect(
      resolve(line(12, []), tables: null).source,
      SaleRequestPriceSource.pending,
    );
    expect(resolve(line(12, [])).source, SaleRequestPriceSource.columns);
  });

  test('waits if incomplete class membership could change the winner', () {
    final rows = [
      row(retail, 101),
      row(caseTable, 110, minimum: 50, classMinimum: 10),
    ];
    final result = resolver.resolveCart(
      items: [
        line(4, rows, productClass: 30),
        line(6, rows, packing: 202, productClass: null),
      ],
      requestType: template,
      level: SaleRequestPriceTypeLevel.scale,
      tables: catalog,
    );
    expect(result.first.price.source, SaleRequestPriceSource.pending);
  });

  test('waits on a malformed cyclic fallback instead of guessing', () {
    final result = resolve(
      line(12, [row(caseTable, 0, minimum: 12)]),
      tables: {
        caseTable: const SaleRequestPriceTable(
          isActiveForStore: true,
          isAllowedToUser: true,
          fallbackCode: caseTable,
        ),
      },
    );
    expect(result.source, SaleRequestPriceSource.pending);
  });
}
