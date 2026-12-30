import 'package:celta_inventario/exceptions/exceptions.dart';

class SupabasePrintLabelProblemReportDatasourceException extends AppException {
  final int? statusCode;
  final String code;

  SupabasePrintLabelProblemReportDatasourceException({
    required this.code,
    required String message,
    this.statusCode,
  }) : super(message);
}
