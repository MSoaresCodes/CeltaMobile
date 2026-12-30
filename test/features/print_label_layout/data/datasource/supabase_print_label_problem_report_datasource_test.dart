import 'dart:async';
import 'dart:convert';

import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/features/print_label_layout/data/datasource/datasource.dart';
import 'package:celta_inventario/features/print_label_layout/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

class _Storage extends Mock implements SupabaseStorageService {}

class _FunctionsSpy extends Fake implements SupabaseFunctionsService {
  late Future<SupabaseFunctionResult> Function() response;
  late String functionName;
  late Map<String, String> body;
  late List<SupabaseUpload> files;
  int calls = 0;
  @override
  Future<SupabaseFunctionResult> invoke(
    String function, {
    required Map<String, String> body,
    required List<SupabaseUpload> files,
  }) {
    calls++;
    functionName = function;
    this.body = body;
    this.files = files;
    return response();
  }
}

void main() {
  late _FunctionsSpy functionsClient;
  late MockSupabaseDatabaseService database;
  late MockSupabaseAuthService auth;
  late _Storage storage;
  SupabasePrintLabelProblemReportDatasource makeDatasource({
    Duration timeout = const Duration(seconds: 30),
  }) => SupabasePrintLabelProblemReportDatasource(
    database: database,
    auth: auth,
    storage: storage,
    functions: functionsClient,
    timeout: timeout,
  );
  late SupabasePrintLabelProblemReportDatasource sut;
  late PrintLabelProblemReportModel report;
  const physicalLabelWebp = [1, 2, 3];
  const canvasPreviewWebp = [4, 5, 6];

  setUp(() {
    functionsClient = _FunctionsSpy();
    auth = MockSupabaseAuthService();
    database = MockSupabaseDatabaseService();
    storage = _Storage();
    when(() => auth.hasSession).thenReturn(false);
    sut = makeDatasource();
    report = PrintLabelProblemReportModel.fromEntity(
      EntityFactory.makePrintLabelProblemReportEntity(),
    );
  });

  test('submit sends the exact metadata and both WebP files', () async {
    functionsClient.response = () async => (
      status: 201,
      data: PrintLabelProblemReportSubmissionResultModel.fromEntity(
        EntityFactory.makePrintLabelProblemReportSubmissionResultEntity(),
      ).toJson(),
    );

    await sut.submit(
      report: report,
      physicalLabelWebp: physicalLabelWebp,
      canvasPreviewWebp: canvasPreviewWebp,
    );

    final body = functionsClient.body;
    final reportJson = report.toJson();
    expect(jsonDecode(body['metadata']!) as Map, {
      'schema_version': reportJson['schema_version'],
      'idempotency_key': reportJson['idempotency_key'],
      'supabase_enterprise_id': reportJson['supabase_enterprise_id'],
      'erp_enterprise_code': reportJson['erp_enterprise_code'],
      'erp_user_name': reportJson['erp_user_name'],
      'erp_enterprise_name': reportJson['erp_enterprise_name'],
      'description': reportJson['description'],
      'layout_snapshot': reportJson['layout_snapshot'],
      'environment': reportJson['environment'],
    });
    expect(
      functionsClient.functionName,
      SupabasePrintLabelProblemReportDatasource.functionName,
    );
    expect(functionsClient.files, hasLength(2));

    final physicalFile = functionsClient.files[0];
    expect(physicalFile.field, 'physical_label');
    expect(physicalFile.filename, 'physical-label.webp');
    expect(physicalFile.bytes, physicalLabelWebp);

    final canvasFile = functionsClient.files[1];
    expect(canvasFile.field, 'canvas_preview');
    expect(canvasFile.filename, 'canvas-preview.webp');
    expect(canvasFile.bytes, canvasPreviewWebp);
  });

  test('submit maps the successful response', () async {
    final expected =
        EntityFactory.makePrintLabelProblemReportSubmissionResultEntity(
          idempotentReplay: true,
        );
    functionsClient.response = () async => (
      status: 200,
      data: PrintLabelProblemReportSubmissionResultModel.fromEntity(
        expected,
      ).toJson(),
    );

    final result = await sut.submit(
      report: report,
      physicalLabelWebp: physicalLabelWebp,
      canvasPreviewWebp: canvasPreviewWebp,
    );

    expect(result.toEntity(), expected);
  });

  test('submit maps a validation error', () async {
    functionsClient.response = () async => throw const SupabaseServiceException(
      statusCode: 400,
      code: 'invalid_metadata',
      message: 'description has an invalid length',
    );

    try {
      await sut.submit(
        report: report,
        physicalLabelWebp: physicalLabelWebp,
        canvasPreviewWebp: canvasPreviewWebp,
      );
      fail('Expected a datasource exception.');
    } on SupabasePrintLabelProblemReportDatasourceException catch (error) {
      expect(error.statusCode, 400);
      expect(error.code, 'invalid_metadata');
      expect(error.message, 'description has an invalid length');
    }
  });

  test('submit maps a timeout', () async {
    sut = makeDatasource(timeout: const Duration(milliseconds: 1));
    final response = Completer<SupabaseFunctionResult>();
    functionsClient.response = () => response.future;

    try {
      await sut.submit(
        report: report,
        physicalLabelWebp: physicalLabelWebp,
        canvasPreviewWebp: canvasPreviewWebp,
      );
      fail('Expected a datasource exception.');
    } on SupabasePrintLabelProblemReportDatasourceException catch (error) {
      expect(error.statusCode, isNull);
      expect(error.code, 'request_timeout');
      expect(functionsClient.calls, 1);
      expect(error.message, 'The report submission timed out.');
    }
  });

  test('submit maps a server error without retrying', () async {
    functionsClient.response = () async => throw const SupabaseServiceException(
      statusCode: 503,
      code: 'submission_unavailable',
      message: 'report submission is unavailable',
    );

    try {
      await sut.submit(
        report: report,
        physicalLabelWebp: physicalLabelWebp,
        canvasPreviewWebp: canvasPreviewWebp,
      );
      fail('Expected a datasource exception.');
    } on SupabasePrintLabelProblemReportDatasourceException catch (error) {
      expect(error.statusCode, 503);
      expect(error.code, 'submission_unavailable');
      expect(error.message, 'report submission is unavailable');
      expect(functionsClient.calls, 1);
    }
  });

  Future<List<Map>> query() => database.selectList(
    'print_label_problem_reports',
    orderBy: 'created_at',
    ascending: false,
  );
  Future<String> sign(String path) =>
      storage.createSignedUrl('print-label-problem-reports', path, 3600);
  Map row() {
    final json = report.toJson();
    return {
      ...json,
      'id': 'report-1',
      'created_at': '2026-01-01T00:00:00Z',
      'status': 'submitted',
      'enterprise_id': json['supabase_enterprise_id'],
      'creator_user_name': json['erp_user_name'],
      'creator_enterprise_name': json['erp_enterprise_name'],
      for (final field in ['physical_label', 'canvas_preview']) ...{
        '${field}_path': '$field.webp',
        '${field}_bytes': json[field]['byte_length'],
        '${field}_width': json[field]['width'],
        '${field}_height': json[field]['height'],
        '${field}_confirmed': true,
      },
    };
  }

  Matcher failure(String code) => throwsA(
    isA<SupabasePrintLabelProblemReportDatasourceException>().having(
      (e) => e.code,
      'code',
      code,
    ),
  );
  test('getAll skips refresh without a session and accepts no rows', () async {
    when(query).thenAnswer((_) async => []);
    expect(await sut.getAll(), isEmpty);
    verifyNever(auth.refreshSession);
    verify(query).called(1);
    verifyZeroInteractions(storage);
  });
  test(
    'getAll refreshes before querying and signs both paths for one hour',
    () async {
      when(() => auth.hasSession).thenReturn(true);
      when(auth.refreshSession).thenAnswer((_) async {});
      when(query).thenAnswer((_) async => [row()]);
      when(
        () => sign('physical_label.webp'),
      ).thenAnswer((_) async => 'physical-url');
      when(
        () => sign('canvas_preview.webp'),
      ).thenAnswer((_) async => 'preview-url');
      final result = (await sut.getAll()).single;
      verifyInOrder([auth.refreshSession, query]);
      expect(result.id, 'report-1');
      expect(result.physicalLabelPath, 'physical-url');
      expect(result.canvasPreviewPath, 'preview-url');
    },
  );
  test('getAll stops after refresh fails and preserves status', () async {
    when(() => auth.hasSession).thenReturn(true);
    when(auth.refreshSession).thenThrow(
      const SupabaseServiceException(
        code: 'expired',
        message: 'expired',
        statusCode: 401,
      ),
    );
    await expectLater(
      sut.getAll(),
      throwsA(
        isA<SupabasePrintLabelProblemReportDatasourceException>()
            .having((e) => e.statusCode, 'status', 401)
            .having((e) => e.code, 'code', 'expired'),
      ),
    );
    verifyZeroInteractions(database);
  });
  for (final key in ['physical_label_path', 'canvas_preview_path']) {
    test('getAll rejects missing $key before signing', () async {
      when(query).thenAnswer((_) async => [row()..remove(key)]);
      await expectLater(sut.getAll(), failure('missing_attachment'));
      verifyZeroInteractions(storage);
    });
  }
  test('getAll preserves storage errors for missing objects', () async {
    when(query).thenAnswer((_) async => [row()]);
    when(() => sign('physical_label.webp')).thenAnswer((_) async => 'signed');
    when(() => sign('canvas_preview.webp')).thenAnswer(
      (_) async => throw const SupabaseServiceException(
        code: 'not_found',
        message: 'missing',
      ),
    );
    await expectLater(sut.getAll(), failure('not_found'));
  });
  test('getAll maps query timeouts', () async {
    when(query).thenAnswer((_) => Completer<List<Map>>().future);
    await expectLater(
      makeDatasource(timeout: Duration.zero).getAll(),
      failure('request_timeout'),
    );
  });
  for (final data in <Object>[
    'bad',
    {},
    {'schema_version': 1, 'report_id': 'id', 'created_at': 'invalid'},
  ]) {
    test('submit rejects malformed response $data without retrying', () async {
      functionsClient.response = () async => (status: 200, data: data);
      await expectLater(
        sut.submit(
          report: report,
          physicalLabelWebp: physicalLabelWebp,
          canvasPreviewWebp: canvasPreviewWebp,
        ),
        failure('invalid_response'),
      );
      expect(functionsClient.calls, 1);
    });
  }
  test(
    'submit supplies a report-specific fallback for an empty failure',
    () async {
      functionsClient.response = () async =>
          throw const SupabaseServiceException(
            code: 'server_error',
            message: '',
            statusCode: 500,
          );
      await expectLater(
        sut.submit(
          report: report,
          physicalLabelWebp: physicalLabelWebp,
          canvasPreviewWebp: canvasPreviewWebp,
        ),
        throwsA(
          isA<SupabasePrintLabelProblemReportDatasourceException>().having(
            (e) => e.message,
            'message',
            'The report service could not process the request.',
          ),
        ),
      );
      expect(functionsClient.calls, 1);
    },
  );
}
