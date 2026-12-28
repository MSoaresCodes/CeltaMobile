import 'package:celta_inventario/core/providers/http/http.dart';
import 'package:celta_inventario/features/search_sales/data/datasource/datasource.dart';
import 'package:celta_inventario/features/search_sales/data/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/domain/repositories/repositories.dart';
import 'package:celta_inventario/features/search_sales/presentation/services/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'providers.g.dart';

@riverpod
IEcSaleMovementDatasource ecSaleMovementDatasource(Ref ref) =>
    EcSaleMovementDatasource(ref.watch(httpClientProvider));

@riverpod
IEcSaleMovementRepository ecSaleMovementRepository(Ref ref) =>
    EcSaleMovementRepositoryImpl(ref.watch(ecSaleMovementDatasourceProvider));

@riverpod
IEcPaymentChangeDatasource ecPaymentChangeDatasource(Ref ref) =>
    EcPaymentChangeDatasource(ref.watch(httpClientProvider));

@riverpod
IEcPaymentChangeRepository ecPaymentChangeRepository(Ref ref) =>
    EcPaymentChangeRepositoryImpl(ref.watch(ecPaymentChangeDatasourceProvider));

typedef PaymentChangeArgs = ({int enterpriseId, int movementId});

@Riverpod(dependencies: [])
PaymentChangeArgs paymentChangeArgs(Ref ref) =>
    throw StateError('Payment changes require a PaymentChangeScope.');

@riverpod
ReceiptCameraService receiptCameraService(Ref ref) =>
    const ReceiptCameraService();

@riverpod
IReceiptOcrDatasource receiptOcrDatasource(Ref ref) =>
    const ReceiptOcrDatasource();

@riverpod
IReceiptRepository receiptRepository(Ref ref) =>
    ReceiptRepositoryImpl(ref.watch(receiptOcrDatasourceProvider));
