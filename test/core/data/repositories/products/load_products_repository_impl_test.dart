import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/data/datasource/products/products.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../../../mocks/product_search_factory.dart';

import 'package:celta_inventario/core/data/repositories/products/products.dart';

class _Datasource extends Mock implements IEcSearchProductsDatasource {}

void main() {
  const params = ProductSearchFactory.params;
  const searchParams = ProductSearchFactory.searchParams;
  final detailsParams = ProductSearchFactory.detailsParams();
  late _Datasource source;
  late LoadProductsRepositoryImpl repository;
  setUp(() {
    source = _Datasource();
    repository = LoadProductsRepositoryImpl(source);
  });
  Future<ProductPageModel> searchCall() =>
      source.search(params: params, searchParams: searchParams);
  Future<ProductDetailsModel> detailsCall() =>
      source.loadDetails(params: params, detailsParams: detailsParams);
  test('search exposes a domain page without fetching details', () async {
    final page = ProductSearchFactory.page();
    when(searchCall).thenAnswer((_) async => page);
    expect(
      await repository.search(params: params, searchParams: searchParams),
      page.toEntity(),
    );
    verify(searchCall).called(1);
    verifyNoMoreInteractions(source);
  });
  test('loadDetails exposes the selected domain result', () async {
    final details = ProductSearchFactory.details();
    when(detailsCall).thenAnswer((_) async => details);
    expect(
      await repository.loadDetails(
        params: params,
        detailsParams: detailsParams,
      ),
      details.toEntity(),
    );
    verify(detailsCall).called(1);
    verifyNoMoreInteractions(source);
  });
  final invalidResponse = throwsA(
    isA<BsError>().having(
      (error) => error.failure,
      'failure',
      CoreFailure.invalidResponseStructure,
    ),
  );

  for (final field in ['actualPage', 'recordsByPage']) {
    test('search rejects a mismatched $field', () async {
      when(searchCall).thenAnswer(
        (_) async => ProductPageModel.fromJson({
          ...ProductSearchFactory.page().toJson(),
          field: 1,
        }),
      );
      await expectLater(
        repository.search(params: params, searchParams: searchParams),
        invalidResponse,
      );
    });
  }

  for (final field in ['enterpriseCode', 'productCode', 'productPackingCode']) {
    test('loadDetails rejects a mismatched $field', () async {
      when(detailsCall).thenAnswer(
        (_) async => ProductDetailsModel.fromJson({
          ...ProductSearchFactory.details().toJson(),
          field: 99,
        }),
      );
      await expectLater(
        repository.loadDetails(params: params, detailsParams: detailsParams),
        invalidResponse,
      );
    });
  }

  test('search and loadDetails do not retry failures', () async {
    when(searchCall).thenThrow(StateError('failed'));
    when(detailsCall).thenThrow(StateError('failed'));
    await expectLater(
      repository.search(params: params, searchParams: searchParams),
      throwsStateError,
    );
    await expectLater(
      repository.loadDetails(params: params, detailsParams: detailsParams),
      throwsStateError,
    );
    verify(searchCall).called(1);
    verify(detailsCall).called(1);
    verifyNoMoreInteractions(source);
  });
}
