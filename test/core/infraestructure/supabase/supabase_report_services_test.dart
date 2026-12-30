import 'dart:convert';

import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/providers/supabase/supabase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _PkceStorage extends Fake implements GotrueAsyncStorage {}

void main() {
  late ProviderContainer container;
  late http.Response Function(http.Request) respond;
  const headers = {'content-type': 'application/json'};
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final instance = await Supabase.initialize(
      url: 'https://example.invalid',
      publishableKey: 'test-key',
      httpClient: MockClient((request) async => respond(request)),
      authOptions: FlutterAuthClientOptions(
        pkceAsyncStorage: _PkceStorage(),
        localStorage: const EmptyLocalStorage(),
        detectSessionInUri: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    addTearDown(instance.dispose);
  });
  setUp(() {
    container = ProviderContainer.test();
  });
  test(
    'providers reuse the initialized client without a persisted session',
    () {
      expect(container.read(supabaseAuthServiceProvider).currentUser, isNull);
      final database = container.read(supabaseDatabaseServiceProvider);
      expect(container.read(supabaseDatabaseServiceProvider), same(database));
    },
  );
  test('selectList sends descending order and returns rows', () async {
    respond = (request) {
      expect(request.url.path, '/rest/v1/reports');
      expect(
        request.url.queryParameters['order'],
        startsWith('created_at.desc'),
      );
      return http.Response(
        '[{"id":1}]',
        200,
        request: request,
        headers: headers,
      );
    };
    final rows = await container
        .read(supabaseDatabaseServiceProvider)
        .selectList('reports', orderBy: 'created_at', ascending: false);
    expect(rows.single['id'], 1);
  });
  test('selectList preserves database error codes', () async {
    respond = (request) => http.Response(
      '{"code":"42501","message":"denied"}',
      403,
      request: request,
      headers: headers,
    );
    await expectLater(
      container
          .read(supabaseDatabaseServiceProvider)
          .selectList('reports', orderBy: 'created_at', ascending: false),
      throwsA(
        isA<SupabaseServiceException>().having((e) => e.code, 'code', '42501'),
      ),
    );
  });
  test('createSignedUrl forwards the bucket, path and expiry', () async {
    respond = (request) {
      expect(request.url.path, '/storage/v1/object/sign/reports/file.webp');
      expect(jsonDecode(request.body)['expiresIn'], 3600);
      return http.Response(
        '{"signedURL":"/signed/file.webp"}',
        200,
        request: request,
        headers: headers,
      );
    };
    expect(
      await container
          .read(supabaseStorageServiceProvider)
          .createSignedUrl('reports', 'file.webp', 3600),
      endsWith('/signed/file.webp'),
    );
  });
  test('createSignedUrl preserves storage status on missing files', () async {
    respond = (request) => http.Response(
      '{"statusCode":"404","error":"not_found","message":"missing"}',
      404,
      request: request,
      headers: headers,
    );
    await expectLater(
      container
          .read(supabaseStorageServiceProvider)
          .createSignedUrl('reports', 'file.webp', 3600),
      throwsA(
        isA<SupabaseServiceException>().having(
          (e) => e.statusCode,
          'status',
          404,
        ),
      ),
    );
  });
  for (final status in [201, 400, 503]) {
    test(
      'invoke forwards multipart bytes and preserves HTTP $status and body',
      () async {
        var calls = 0;
        respond = (request) {
          calls++;
          expect(request.url.path, '/functions/v1/report');
          expect(request.method, 'POST');
          final body = latin1.decode(request.bodyBytes);
          expect(body, contains('name="metadata"'));
          expect(body, contains('name="photo"; filename="photo.webp"'));
          expect(body, contains(String.fromCharCodes([0, 255, 42])));
          return http.Response(
            status == 503
                ? '{"error":{"code":"submission_unavailable","message":"busy"}}'
                : '{"value":1}',
            status,
            request: request,
            headers: headers,
          );
        };
        final request = container
            .read(supabaseFunctionsServiceProvider)
            .invoke(
              'report',
              body: {'metadata': '{}'},
              files: [
                (field: 'photo', filename: 'photo.webp', bytes: [0, 255, 42]),
              ],
            );
        if (status != 201) {
          await expectLater(
            request,
            throwsA(
              isA<SupabaseServiceException>()
                  .having((e) => e.statusCode, 'status', status)
                  .having(
                    (e) => e.code,
                    'code',
                    status == 503 ? 'submission_unavailable' : 'server_error',
                  ),
            ),
          );
          expect(calls, 1);
          return;
        }
        final response = await request;
        expect(response.status, status);
        expect(response.data, {'value': 1});
      },
    );
  }
  test('RPC writes preserve duplicate details and are sent once', () async {
    var calls = 0;
    respond = (request) {
      calls++;
      expect(request.method, 'POST');
      return http.Response(
        '{"code":"23505","message":"duplicate key value","details":"existing id"}',
        409,
        request: request,
        headers: headers,
      );
    };
    await expectLater(
      container.read(supabaseDatabaseServiceProvider).rpc<void>('save'),
      throwsA(
        isA<SupabaseServiceException>()
            .having((e) => e.code, 'code', '23505')
            .having((e) => e.details, 'details', 'existing id'),
      ),
    );
    expect(calls, 1);
  });
  test('RPC writes are not retried on temporary server failure', () async {
    var calls = 0;
    respond = (request) {
      calls++;
      return http.Response(
        '{"code":"unavailable","message":"busy"}',
        503,
        request: request,
        headers: headers,
      );
    };
    await expectLater(
      container.read(supabaseDatabaseServiceProvider).rpc<void>('save'),
      throwsA(
        isA<SupabaseServiceException>().having(
          (e) => e.code,
          'code',
          'unavailable',
        ),
      ),
    );
    expect(calls, 1);
  });
}
