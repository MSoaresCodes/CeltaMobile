import 'dart:convert';

import 'package:celta_inventario/core/domain/errors/errors.dart';
import 'package:celta_inventario/core/providers/supabase/supabase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late ProviderContainer container;
  late http.Response Function(http.Request) respond;
  const headers = {'content-type': 'application/json'};
  setUp(() {
    final client = SupabaseClient(
      'https://example.invalid',
      'test-key',
      httpClient: MockClient((request) async => respond(request)),
    );
    addTearDown(client.dispose);
    container = ProviderContainer.test(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
  });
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
  for (final status in [201, 400]) {
    test(
      'invoke forwards multipart bytes and preserves HTTP $status and body',
      () async {
        respond = (request) {
          expect(request.url.path, '/functions/v1/report');
          expect(request.method, 'POST');
          final body = latin1.decode(request.bodyBytes);
          expect(body, contains('name="metadata"'));
          expect(body, contains('name="photo"; filename="photo.webp"'));
          expect(body, contains(String.fromCharCodes([0, 255, 42])));
          return http.Response(
            '{"value":1}',
            status,
            request: request,
            headers: headers,
          );
        };
        final response = await container
            .read(supabaseFunctionsServiceProvider)
            .invoke(
              'report',
              body: {'metadata': '{}'},
              files: [
                (field: 'photo', filename: 'photo.webp', bytes: [0, 255, 42]),
              ],
            );
        expect(response.status, status);
        expect(response.data, {'value': 1});
      },
    );
  }
}
