import 'package:celta_inventario/features/adjust_sale_price/data/datasource/datasource.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/models/models.dart';
import 'package:celta_inventario/features/adjust_sale_price/data/repositories/repositories.dart';
import 'package:celta_inventario/features/adjust_sale_price/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Datasource extends Mock implements ISoapGetPriceTablesDatasource {}

BSFPriceTableEntity makePriceTable() => const BSFPriceTableEntity(
  code: 1017,
  name: 'Clube',
  allowsOffer: true,
  minimumQuantity: 1,
  userCanChange: false,
);

void main() {
  late _Datasource datasource;
  late SoapGetPriceTablesRepositoryImpl repository;

  setUp(() {
    datasource = _Datasource();
    repository = SoapGetPriceTablesRepositoryImpl(datasource: datasource);
  });

  const workingUrl = 'https://example.test';
  const identity = 'seller-1';

  test(
    'getPriceTables maps rows to domain entities and preserves permissions',
    () async {
      final table = makePriceTable();
      when(
        () => datasource.getPriceTables(
          workingUrl: workingUrl,
          crossIdentity: identity,
          enterpriseCode: 42,
        ),
      ).thenAnswer((_) async => [BSFPriceTableModel.fromEntity(table)]);

      final tables = await repository.getPriceTables(
        workingUrl: workingUrl,
        crossIdentity: identity,
        enterpriseCode: 42,
      );

      expect(tables, [table]);
      expect(tables.single.runtimeType, BSFPriceTableEntity);
    },
  );

  test('getPriceTables propagates datasource errors', () async {
    final error = StateError('Service failure');
    when(
      () => datasource.getPriceTables(
        workingUrl: workingUrl,
        crossIdentity: identity,
        enterpriseCode: 42,
      ),
    ).thenThrow(error);

    await expectLater(
      repository.getPriceTables(
        workingUrl: workingUrl,
        crossIdentity: identity,
        enterpriseCode: 42,
      ),
      throwsA(same(error)),
    );
  });
}
