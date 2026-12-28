import 'dart:async';

import 'package:celta_inventario/core/presentation/controllers/enterprises/enterprises.dart';

import 'package:celta_inventario/features/search_sales/domain/entities/entities.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/presentation/controllers/controllers.dart';
import 'package:celta_inventario/features/search_sales/presentation/models/models.dart';
import 'package:celta_inventario/features/search_sales/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../data/sale_movement_test_factory.dart';

class _Repository extends Mock implements IReceiptRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const path = 'receipt.jpg';
  const parser = ReceiptParser();
  final query = SaleMovementTestFactory.makeDetailsQuery(movementId: 701);
  late _Repository repository;
  late ProviderContainer container;
  late ReceiptCaptureController controller;

  setUp(() {
    repository = _Repository();
    container = ProviderContainer.test(
      overrides: [
        receiptRepositoryProvider.overrideWithValue(repository),
        enterprisesStateControllerProvider().overrideWith(
          () => FakeEnterprisesStateController([]),
        ),
      ],
    );
    controller = container.read(receiptCaptureControllerProvider.notifier);
  });

  test('camera selection suppresses a second pick until completion', () async {
    final pending = Completer<String?>();
    final picked = controller.pick(camera: () => pending.future);
    expect(
      container.read(receiptCaptureControllerProvider),
      ReceiptCaptureOperation.picking,
    );
    expect(await controller.pick(), isNull);
    pending.complete(path);
    expect(await picked, path);
    expect(
      container.read(receiptCaptureControllerProvider),
      ReceiptCaptureOperation.idle,
    );
    verifyNoMoreInteractions(repository);
  });
  test('pick returns the selected file without starting OCR', () async {
    when(repository.pick).thenAnswer((_) async => path);
    expect(await controller.pick(), path);
    verify(repository.pick).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('pick preserves cancellation', () async {
    when(repository.pick).thenAnswer((_) async => null);
    expect(await controller.pick(), isNull);
  });

  test('read binds a complete receipt to the selected sale', () async {
    final reading = parser.parse(
      r'Comprovante PIX realizado R$ 10,00 01/01/2025',
    );
    when(() => repository.read(path)).thenAnswer((_) async => reading);
    final input = await controller.read(query, path);
    expect(input?.query, same(query));
    expect(input?.imagePath, path);
    expect(input?.reading, same(reading));
  });

  test('read leaves incomplete images available for replacement', () async {
    when(
      () => repository.read(path),
    ).thenAnswer((_) async => parser.parse('PIX'));
    final input = await controller.read(query, path);
    expect(input, isNotNull);
    expect(
      controller.check(input!),
      containsAll([
        ReceiptIssue.unknownDocument,
        ReceiptIssue.missingAmount,
        ReceiptIssue.missingDate,
        ReceiptIssue.unknownStatus,
        ReceiptIssue.recipientUnverified,
      ]),
    );
    verifyNever(() => repository.release(path));
  });

  test('read preserves image format errors', () async {
    when(() => repository.read(path)).thenThrow(const FormatException());
    final result = controller.read(query, path);
    await expectLater(result, throwsFormatException);
    expect(
      container.read(receiptCaptureControllerProvider),
      ReceiptCaptureOperation.idle,
    );
  });

  test('release works after the capture provider is disposed', () async {
    when(() => repository.release(path)).thenAnswer((_) async {});
    final releaseImage = controller.releaseImage;
    container.invalidate(receiptCaptureControllerProvider);
    await container.pump();
    await releaseImage(path);
    verify(() => repository.release(path)).called(1);
  });
}
