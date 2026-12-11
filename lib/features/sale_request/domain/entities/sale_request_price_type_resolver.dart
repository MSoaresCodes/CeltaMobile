import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/sale_request/domain/entities/entities.dart';

/// ERP rollout levels for applying price tables to the charged unit price.
enum SaleRequestPriceTypeLevel {
  /// Use the existing pricing rules for the charged price.
  shadow,

  /// Apply the table fixed by the order template and its fallback.
  indicated,

  /// Also apply the quantity ladder and base tables for unfixed templates.
  scale,
}

enum SaleRequestPriceSource { pending, columns, table }

/// Computes the estimated unit price from the ERP's price tables.
///
/// The estimate covers table selection and that table's offer. ProcessCart
/// supplies the final values after customer negotiations, discounts and taxes.
/// The proposed change is evaluated on a copy so a preview can be cancelled.
class SaleRequestPriceTypeResolver {
  const SaleRequestPriceTypeResolver();

  SaleRequestPriceTypeLevel? releaseLevelForTemplate(
    BSFRequestTypeEntity? template,
  ) {
    // Match BSF's wire codes explicitly. An unknown level needs confirmation.
    return switch (template?.salePriceTypeLevel) {
      0 => SaleRequestPriceTypeLevel.shadow,
      1 => SaleRequestPriceTypeLevel.indicated,
      2 => SaleRequestPriceTypeLevel.scale,
      _ => null,
    };
  }

  bool shouldPreviewTablePrices(
    BSFRequestTypeEntity? template,
    Iterable<BSFProductItemEntity> items,
  ) {
    if (template?.unitValueType != PracticedPriceType.definedBySystem) {
      return false;
    }
    return switch (releaseLevelForTemplate(template)) {
      SaleRequestPriceTypeLevel.shadow => false,
      SaleRequestPriceTypeLevel.indicated =>
        (template?.fixedPriceTypeCode ?? 0) > 0,
      SaleRequestPriceTypeLevel.scale => true,
      null => items.any((item) => item.priceTypes != null),
    };
  }

  BSFProductItemEntity itemWithResolvedPrice(
    SaleRequestPricedLine line,
    BSFRequestTypeEntity? template,
  ) {
    final item = line.item;
    if (template?.allowAlterCostOrSalePrice == true &&
        item.priceOrigin == SaleRequestPriceOrigin.manual) {
      return item;
    }
    final price = line.price;
    final value = price.source == SaleRequestPriceSource.columns
        ? _columnPriceForQuantity(item)
        : price.unitPrice;
    return item.copyWith(
      value: value,
      annulValue: value == null,
      priceTypeCode: price.priceTypeCode,
      priceTypeMinimumQuantity: price.minimumQuantity,
      annulAppliedPriceType: price.source == SaleRequestPriceSource.pending,
      priceOrigin: SaleRequestPriceOrigin.estimate,
    );
  }

  double _columnPriceForQuantity(BSFProductItemEntity item) {
    final minimum = item.priceCost?.mininumQuantityForWholeSale ?? 0;
    if (minimum > 0 && (item.quantity ?? 0) >= minimum && item.wholePrice > 0) {
      return item.wholePrice;
    }
    return item.retailPrice;
  }

  static const SaleRequestResolvedPrice _pending = SaleRequestResolvedPrice(
    source: SaleRequestPriceSource.pending,
    unitPrice: null,
    priceTypeCode: null,
    minimumQuantity: null,
  );

  static const SaleRequestResolvedPrice _columns = SaleRequestResolvedPrice(
    source: SaleRequestPriceSource.columns,
    unitPrice: null,
    priceTypeCode: 0,
    minimumQuantity: null,
  );

  // ERP base priority is distinct from the numeric order of the table codes.
  static const _baseTables = [
    BSFInternalPriceType.retail,
    BSFInternalPriceType.ecommerce,
    BSFInternalPriceType.wholesale,
  ];

  /// Pass a catalog for the current store and pricing user only when it is
  /// complete. With a null catalog, product rows can establish direct prices.
  /// Column results delegate to the existing column pricing flow.
  List<SaleRequestPricedLine> resolveCart({
    required Iterable<BSFProductItemEntity> items,
    required BSFRequestTypeEntity? requestType,
    required SaleRequestPriceTypeLevel? level,
    Map<int, SaleRequestPriceTable>? tables,
    SaleRequestQuantityChange? change,
    // Each search result is a separate one-unit addition to the same cart.
    Iterable<BSFProductItemEntity>? unitPricesForSearchedItemsAtQuantityOne,
  }) {
    final cart = _cartAppliedQuantityChanges(items, change);
    final packingQuantities = <int, double>{};
    final classQuantities = <int, double>{};
    var unknownClassQuantity = 0.0;

    // A packing minimum counts that packing only. A class minimum counts all
    // packings in the same product class. Index both once for the entire cart.
    for (final item in cart) {
      final quantity = item.quantity ?? 0;
      if (quantity <= 0) continue;
      final packing = item.productPackingCode;
      if (packing != null && packing > 0) {
        packingQuantities.update(
          packing,
          (sum) => sum + quantity,
          ifAbsent: () => quantity,
        );
      }
      final productClass = item.classCode;
      // Zero means explicitly unclassified. Null means the source omitted it.
      if (productClass == null) {
        unknownClassQuantity += quantity;
      } else if (productClass > 0) {
        classQuantities.update(
          productClass,
          (sum) => sum + quantity,
          ifAbsent: () => quantity,
        );
      }
    }

    return <SaleRequestPricedLine>[
      for (final item in unitPricesForSearchedItemsAtQuantityOne ?? cart)
        SaleRequestPricedLine(
          item: item,
          price: _resolveLine(
            item: item,
            requestType: requestType,
            level: level,
            packingQuantity: unitPricesForSearchedItemsAtQuantityOne == null
                ? packingQuantities[item.productPackingCode] ??
                      item.quantity ??
                      0
                : (packingQuantities[item.productPackingCode] ?? 0) + 1,
            classQuantity:
                (classQuantities[item.classCode] ?? 0) +
                (unitPricesForSearchedItemsAtQuantityOne != null &&
                        (item.classCode ?? 0) > 0
                    ? 1
                    : 0),
            unknownClassQuantity: unknownClassQuantity,
            tables: tables,
          ),
        ),
    ];
  }

  List<BSFProductItemEntity> _cartAppliedQuantityChanges(
    Iterable<BSFProductItemEntity> items,
    SaleRequestQuantityChange? change,
  ) {
    if (change == null) return items.toList(growable: false);
    final packing = change.item.productPackingCode;
    final proposed = <BSFProductItemEntity>[];
    var quantity = change.quantity;
    int? position;
    for (final item in items) {
      final matches = packing != null && packing > 0
          ? item.productPackingCode == packing
          : identical(item, change.item);
      if (matches) {
        position ??= proposed.length;
        // An add increases the packing total. An edit replaces that total.
        if (change.addToExistingQuantity) quantity += item.quantity ?? 0;
      } else {
        proposed.add(item);
      }
    }
    // Omitting a zero-quantity line lets the other class members reprice.
    if (quantity > 0) {
      proposed.insert(
        position ?? proposed.length,
        change.item.copyWith(quantity: quantity),
      );
    }
    return proposed;
  }

  SaleRequestResolvedPrice _resolveLine({
    required BSFProductItemEntity item,
    required BSFRequestTypeEntity? requestType,
    required SaleRequestPriceTypeLevel? level,
    required double packingQuantity,
    required double classQuantity,
    required double unknownClassQuantity,
    required Map<int, SaleRequestPriceTable>? tables,
  }) {
    final mode = requestType?.unitValueType;
    // BSF enables table prices in stages. Shadow and cost/manual templates
    // keep their applicable pricing rules. Indicated enables fixed tables only.
    if (level == SaleRequestPriceTypeLevel.shadow ||
        (mode != null && mode != PracticedPriceType.definedBySystem)) {
      return _columns;
    }
    if (mode == null || level == null) return _pending;
    final fixedCode = requestType?.fixedPriceTypeCode ?? 0;
    if (fixedCode == 0 && level == SaleRequestPriceTypeLevel.indicated) {
      return _columns;
    }
    final priceTypes = item.priceTypes;
    if (priceTypes == null) return _pending;
    final rows = {for (final row in priceTypes) row.priceTypeCode: row};

    if (fixedCode != 0) {
      // A fixed table takes precedence at any quantity. A restricted fixed
      // table starts at its fallback. Neither path enters the quantity ladder.
      final table = tables?[fixedCode];
      if (tables != null && table == null) return _columns;
      final allowed =
          table?.isAllowedToUser ?? rows[fixedCode]?.isAllowedToUser;
      if (allowed == null) return _pending;
      if (!allowed && table == null) return _pending;
      return _followFallback(
        allowed ? fixedCode : table?.fallbackCode,
        rows,
        tables,
      );
    }

    final candidates = <({int code, double minimum})>[];
    var possibleClassMinimum = 0.0;
    for (final row in rows.values) {
      final table = tables?[row.priceTypeCode];
      if ((tables != null && table?.isActiveForStore != true) ||
          !(table?.isAllowedToUser ?? row.isAllowedToUser)) {
        continue;
      }
      var minimum = 0.0;
      // The API already resolved inheritance from the packing row, store
      // association and table. Packing minimum 1 never qualifies by quantity.
      final packingMinimum = row.effectiveMinimumQuantity;
      if (packingMinimum > 1 && _reaches(packingQuantity, packingMinimum)) {
        minimum = packingMinimum;
      }
      final classMinimum = row.classMinimumQuantity ?? 0;
      // A positive class minimum can qualify on its own, including 1. When
      // both minima are reached, rank this table by the higher threshold.
      if (classMinimum > minimum) {
        if (_reaches(classQuantity, classMinimum)) {
          minimum = classMinimum;
        } else if ((item.classCode == null ||
                (item.classCode! > 0 &&
                    _reaches(
                      classQuantity + unknownClassQuantity,
                      classMinimum,
                    ))) &&
            classMinimum > possibleClassMinimum) {
          possibleClassMinimum = classMinimum;
        }
      }
      if (minimum > 0) {
        candidates.add((code: row.priceTypeCode, minimum: minimum));
      }
    }
    // BSF ranks by highest reached minimum and then lowest table code.
    // A higher tier can charge more, so unit price does not affect the ranking.
    candidates.sort((a, b) {
      final byMinimum = b.minimum.compareTo(a.minimum);
      return byMinimum == 0 ? a.code.compareTo(b.code) : byMinimum;
    });

    for (final candidate in candidates) {
      // Missing class IDs can hide a qualifying tier. Pause only if that tier
      // could outrank or tie the current choice.
      if (possibleClassMinimum >= candidate.minimum) return _pending;
      final price = _followFallback(
        candidate.code,
        rows,
        tables,
        reachedMinimum: candidate.minimum,
      );
      // A known exhausted fallback allows the next candidate. An unknown
      // fallback might still win once the server's configuration is available.
      if (price.source != SaleRequestPriceSource.columns) return price;
    }
    if (possibleClassMinimum > 0) return _pending;
    if (tables == null) {
      // The SOAP rows are filtered to active tables. A retail row therefore
      // proves which base wins, even without a store catalog.
      return _followFallback(BSFInternalPriceType.retail.code, rows, null);
    }

    // The first active base owns this attempt. If its fallback chain runs out,
    // BSF returns to column pricing without trying another base.
    for (final base in _baseTables) {
      if (tables[base.code]?.isActiveForStore == true) {
        return _followFallback(base.code, rows, tables);
      }
    }
    return _columns;
  }

  SaleRequestResolvedPrice _followFallback(
    int? code,
    Map<int, BSFProductPriceTypeEntity> rows,
    Map<int, SaleRequestPriceTable>? tables, {
    double? reachedMinimum,
  }) {
    final visited = <int>{};
    for (var current = code; current != null;) {
      if (!visited.add(current)) return _pending;
      final table = tables?[current];
      if (tables != null && table == null) return _columns;
      final row = rows[current];
      // BSF checks store activity on fallback targets, including restricted ones.
      if (table?.isActiveForStore != false && row != null) {
        final price = row.allowsOffer && row.offerPrice > 0
            ? row.offerPrice
            : row.salePrice;
        if (price > 0) {
          // The result names the table that supplied the price. If it is a
          // fallback, report that row's own minimum, even if it was not reached.
          // Round the reported minimum up after doing the fractional comparison.
          final minimum =
              (current == code ? reachedMinimum : null) ??
              row.effectiveMinimumQuantity;
          return SaleRequestResolvedPrice(
            source: SaleRequestPriceSource.table,
            unitPrice: price,
            priceTypeCode: current,
            minimumQuantity: minimum.ceil(),
          );
        }
      }
      if (table == null) return _pending;
      current = table.fallbackCode;
    }
    return _columns;
  }

  // Cart quantities are doubles. Allow a small relative tolerance for sums
  // such as 0.1 + 0.7 so a decimal boundary behaves as it does in BSF.
  bool _reaches(double quantity, double minimum) =>
      quantity >= minimum || minimum - quantity <= minimum * 1e-14;
}
