import 'dart:convert';

import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Ocr extends Mock implements IReceiptOcrDatasource {}

void main() {
  late _Ocr source;
  late ReceiptRepositoryImpl repository;
  const path = 'temporary.jpg';
  final reading = const ReceiptParser().parse(
    r'Comprovante PIX realizado R$ 10,00 01/01/2025',
  );
  setUp(() {
    source = _Ocr();
    repository = ReceiptRepositoryImpl(source);
  });

  test('pick preserves cancellation and never starts OCR', () async {
    when(source.pick).thenAnswer((_) async => null);
    expect(await repository.pick(), isNull);
    verify(source.pick).called(1);
    verifyNoMoreInteractions(source);
  });

  test('read only processes the confirmed path', () async {
    when(() => source.read(path)).thenAnswer((_) async => reading);
    expect(await repository.read(path), same(reading));
    verify(() => source.read(path)).called(1);
  });

  test('read preserves invalid image failures', () async {
    when(() => source.read(path)).thenThrow(const FormatException());
    await expectLater(() => repository.read(path), throwsFormatException);
  });

  test('release delegates only the selected file', () async {
    when(() => source.release(path)).thenAnswer((_) async {});
    await repository.release(path);
    verify(() => source.release(path)).called(1);
  });

  test('restoration drops receipt details and local path', () {
    final query = SaleMovementQuery.details(
      enterpriseId: 3,
      movementId: 1,
      billingDay: DateTime(2025),
      documentNumber: '1',
    );
    final input = PaymentReceiptInput(query, path, reading);
    expect(jsonEncode({'receipt': input}), '{"receipt":null}');
  });
}
