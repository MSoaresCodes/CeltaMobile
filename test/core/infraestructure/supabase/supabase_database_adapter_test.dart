import 'dart:async';
import 'dart:convert';

import 'package:celta_inventario/core/infraestructure/infrastructure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late SupabaseDatabaseAdapter service;
  late http.Response Function(http.Request) respond;
  setUp(() {
    final client = SupabaseClient(
      'https://example.invalid',
      'test-key',
      httpClient: MockClient((request) async => respond(request)),
    );
    addTearDown(client.dispose);
    service = SupabaseDatabaseAdapter(client);
  });
  http.Response json(http.Request request, String body) => http.Response(
    body,
    200,
    request: request,
    headers: {'content-type': 'application/json'},
  );

  test(
    'rpc forwards the function and parameters and preserves false',
    () async {
      const params = {'installation_id': 'abc'};
      respond = (request) {
        expect(request.url.path, '/rest/v1/rpc/submitted');
        expect(jsonDecode(request.body), params);
        return json(request, 'false');
      };
      expect(await service.rpc<bool>('submitted', params: params), isFalse);
    },
  );

  test('rpc returns list rows without parameters', () async {
    respond = (request) {
      expect(jsonDecode(request.body), isNull);
      return json(request, '[1,2]');
    };
    expect(await service.rpc<List>('ids'), [1, 2]);
  });
  test('rpc completes for a void response', () async {
    respond = (request) => http.Response('', 204, request: request);
    await expectLater(service.rpc<void>('submit'), completes);
  });
  test('rpc propagates a timeout without retrying', () async {
    final error = TimeoutException('offline');
    var calls = 0;
    respond = (request) {
      calls++;
      throw error;
    };
    await expectLater(service.rpc<void>('submit'), throwsA(same(error)));
    expect(calls, 1);
  });
}
