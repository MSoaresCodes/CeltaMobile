import 'dart:async';
import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/print_label_layout/data/datasource/datasource.dart';
import 'package:celta_inventario/features/print_label_layout/data/models/models.dart';

class SupabasePrintLabelProblemReportDatasource
    implements ISupabasePrintLabelProblemReportDatasource {
  static const functionName = 'create-print-label-problem-report';
  static const _bucketName = 'print-label-problem-reports';
  static const _signedUrlDurationSeconds = 60 * 60;
  static const _defaultTimeout = Duration(seconds: 30);

  final SupabaseDatabaseService database;
  final SupabaseAuthService auth;
  final SupabaseStorageService storage;
  final SupabaseFunctionsService functions;
  final Duration _timeout;

  const SupabasePrintLabelProblemReportDatasource({
    required this.database,
    required this.auth,
    required this.storage,
    required this.functions,
    Duration timeout = _defaultTimeout,
  }) : _timeout = timeout;

  Future<String> _sign(String path) => storage
      .createSignedUrl(_bucketName, path, _signedUrlDurationSeconds)
      .timeout(_timeout);

  @override
  Future<List<ReportedPrintLabelProblemModel>> getAll() async {
    try {
      if (auth.hasSession) {
        await auth.refreshSession().timeout(_timeout);
      }
      final rows = await database
          .selectList(
            'print_label_problem_reports',
            orderBy: 'created_at',
            ascending: false,
          )
          .timeout(_timeout);
      return await Future.wait(
        rows.map((row) async {
          for (final key in ['physical_label_path', 'canvas_preview_path']) {
            final path = row[key];
            if (path is! String || path.trim().isEmpty) {
              throw SupabasePrintLabelProblemReportDatasourceException(
                code: 'missing_attachment',
                message: 'The report is missing a required attachment.',
              );
            }
          }
          final model = ReportedPrintLabelProblemModel.fromJson(row);
          final urls = await Future.wait([
            _sign(model.physicalLabelPath),
            _sign(model.canvasPreviewPath),
          ]);
          return ReportedPrintLabelProblemModel(
            id: model.id,
            createdAt: model.createdAt,
            status: model.status,
            report: model.report,
            physicalLabelPath: urls[0],
            canvasPreviewPath: urls[1],
          );
        }),
      );
    } on TimeoutException {
      throw SupabasePrintLabelProblemReportDatasourceException(
        code: 'request_timeout',
        message: 'The report query timed out.',
      );
    } on SupabaseServiceException catch (error) {
      throw SupabasePrintLabelProblemReportDatasourceException(
        statusCode: error.statusCode,
        code: error.code,
        message: error.message,
      );
    }
  }

  @override
  Future<PrintLabelProblemReportSubmissionResultModel> submit({
    required PrintLabelProblemReportModel report,
    required List<int> physicalLabelWebp,
    required List<int> canvasPreviewWebp,
  }) async {
    final reportJson = report.toJson();
    final metadata = <String, Object?>{
      'schema_version': reportJson['schema_version'],
      'idempotency_key': reportJson['idempotency_key'],
      'supabase_enterprise_id': reportJson['supabase_enterprise_id'],
      'erp_enterprise_code': reportJson['erp_enterprise_code'],
      'erp_user_name': reportJson['erp_user_name'],
      'erp_enterprise_name': reportJson['erp_enterprise_name'],
      'description': reportJson['description'],
      'layout_snapshot': reportJson['layout_snapshot'],
      'environment': reportJson['environment'],
    };

    try {
      final response = await functions
          .invoke(
            functionName,
            body: {'metadata': jsonEncode(metadata)},
            files: [
              (
                field: 'physical_label',
                bytes: physicalLabelWebp,
                filename: 'physical-label.webp',
              ),
              (
                field: 'canvas_preview',
                bytes: canvasPreviewWebp,
                filename: 'canvas-preview.webp',
              ),
            ],
          )
          .timeout(_timeout);

      if (response.status < 200 || response.status >= 300) {
        throw _mapFunctionException(response);
      }
      final data = response.data;
      if (data is Map) {
        try {
          return PrintLabelProblemReportSubmissionResultModel.fromJson(data);
        } on FormatException {
          throw _invalidResponse(response.status);
        } on TypeError {
          throw _invalidResponse(response.status);
        }
      }
      throw _invalidResponse(response.status);
    } on TimeoutException {
      throw SupabasePrintLabelProblemReportDatasourceException(
        code: 'request_timeout',
        message: 'The report submission timed out.',
      );
    }
  }

  SupabasePrintLabelProblemReportDatasourceException _invalidResponse(
    int status,
  ) => SupabasePrintLabelProblemReportDatasourceException(
    statusCode: status,
    code: 'invalid_response',
    message: 'The report service returned an invalid response.',
  );

  SupabasePrintLabelProblemReportDatasourceException _mapFunctionException(
    SupabaseFunctionResult response,
  ) {
    final details = response.data;
    final error = details is Map ? details['error'] : null;
    final code = error is Map ? error['code'] : null;
    final message = error is Map ? error['message'] : null;
    final retryAfterSeconds = details is Map
        ? details['retry_after_seconds']
        : null;

    return SupabasePrintLabelProblemReportDatasourceException(
      statusCode: response.status,
      code: code is String ? code : 'server_error',
      message: message is String
          ? message
          : 'The report service could not process the request.',
      retryAfterSeconds: retryAfterSeconds is num
          ? retryAfterSeconds.toInt()
          : null,
    );
  }
}
