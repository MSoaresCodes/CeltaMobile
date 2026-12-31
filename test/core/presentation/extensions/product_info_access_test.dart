import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/presentation/extensions/extensions.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../mocks/product_search_factory.dart';

void main() {
  test('empty sections and hidden wholesale values do not create tabs', () {
    final details = ProductDetailsModel.fromJson({
      ...ProductSearchFactory.details().toJson(),
      'prices': const {'wholeSalePrice': 0},
      'margins': const {'wholeMargin': 0},
      'costs': const {},
      'storageAreaAddress': '  ',
      'stockByEnterpriseAssociateds': const [],
    });
    expect(details.hasPrices(showMargins: true, hideWholesale: true), isFalse);
    expect(details.hasPrices(showMargins: false, hideWholesale: false), isTrue);
    expect(details.hasMargins(hideWholesale: true), isFalse);
    expect(details.hasMargins(hideWholesale: false), isTrue);
    expect(details.hasCosts, isFalse);
    expect(details.hasAddresses, isFalse);
  });

  test('minimum prices require margins and zero costs remain visible', () {
    final details = ProductDetailsModel.fromJson({
      ...ProductSearchFactory.details().toJson(),
      'prices': const {'retailMinimumPrice': 0},
      'costs': const {'replacementCost': 0},
      'storageAreaAddress': 'A-01',
    });
    expect(
      details.hasPrices(showMargins: false, hideWholesale: false),
      isFalse,
    );
    expect(details.hasPrices(showMargins: true, hideWholesale: false), isTrue);
    expect(details.hasCosts, isTrue);
    expect(details.hasAddresses, isTrue);
  });

  const routine = BsRoutine.generic;
  final summary = ProductSummaryModel.fromEntity(
    ProductSearchFactory.summary(),
  ).toJson();
  test('one eligible section is enough before any details load', () {
    final product = ProductSearchFactory.summary();
    final sections = product.availableInfo(routine);
    expect(sections.hasAny, isTrue);
    expect(sections.prices, isTrue);
    expect(sections.costs, isFalse);
    expect(product.availableInfo(BsRoutine.goodsReceiving).hasAny, isFalse);
    expect(product.availableInfo(BsRoutine.researchOfPrice).hasAny, isFalse);
    expect(
      product
          .availableInfo(
            routine,
            options: ProductSearchDisplayOptionsModel.fromJson(const {
              'hideInfo': true,
            }),
          )
          .hasAny,
      isFalse,
    );
  });
  test('missing eligibility or permission metadata fails closed', () {
    for (final field in ['permissions', 'eligibleDetails']) {
      final row = ProductSummaryModel.fromJson({...summary}..remove(field));
      expect(row.availableInfo(routine).hasAny, isFalse);
    }
    final details = ProductDetailsModel.fromJson(
      ProductSearchFactory.details().toJson()..remove('permissions'),
    );
    expect(
      ProductSearchFactory.summary()
          .availableInfo(routine, detailPermissions: details.permissions)
          .hasAny,
      isFalse,
    );
  });
  test('history remains independent of costs and margins after revocation', () {
    final row = ProductSummaryModel.fromJson({
      ...summary,
      'permissions': const {
        'canViewCosts': true,
        'canViewMargins': true,
        'canViewPurchaseHistory': true,
      },
      'eligibleDetails': const {
        'costs': true,
        'margins': true,
        'purchaseHistory': true,
      },
      'replacementCost': 0,
    });
    expect(row.replacementCost, 0);
    final current = ProductSearchPermissionsModel.fromJson(const {
      'canViewPurchaseHistory': true,
    });
    final sections = row.availableInfo(routine, detailPermissions: current);
    expect(sections.costs, isFalse);
    expect(sections.margins, isFalse);
    expect(sections.purchaseHistory, isTrue);
    expect(
      row
          .availableInfo(routine, detailPermissions: current, historyCount: 0)
          .hasAny,
      isFalse,
    );
  });
}
