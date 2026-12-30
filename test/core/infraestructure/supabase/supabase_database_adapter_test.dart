import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/infraestructure/infrastructure.dart';
import 'package:celta_inventario/core/providers/supabase/supabase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../mocks/mocks.dart';

void main() {
  late SupabaseClientSpy client;
  late SupabaseDatabaseService service;

  setUp(() {
    client = SupabaseClientSpy();
    service = SupabaseDatabaseAdapter(client);
  });

  test('service provider reuses the existing client and adapter', () async {
    final container = ProviderContainer.test(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    client.mockResponse(true);
    final adapter = container.read(supabaseDatabaseServiceProvider);
    expect(await adapter.rpc<bool>('submitted'), isTrue);
    expect(client.lastRpcFunction, 'submitted');
    expect(container.read(supabaseDatabaseServiceProvider), same(adapter));
  });

  test(
    'rpc forwards the function and parameters and preserves false',
    () async {
      const params = {'installation_id': 'abc'};
      client.mockResponse(false);
      expect(await service.rpc<bool>('submitted', params: params), isFalse);
      expect(client.lastRpcFunction, 'submitted');
      expect(client.lastRpcParams, params);
    },
  );

  test('rpc returns a typed list with omitted parameters', () async {
    const rows = [1, 2];
    client.mockResponse(rows);
    expect(await service.rpc<List<int>>('ids'), rows);
    expect(client.lastRpcParams, isNull);
  });

  test('rpc completes for a void response', () async {
    client.mockResponse(null);
    await expectLater(service.rpc<void>('submit'), completes);
  });

  test('rpc propagates the original failure without retrying', () async {
    final error = StateError('failed');
    client.mockFromError(error);
    await expectLater(service.rpc<void>('submit'), throwsA(same(error)));
    expect(client.rpcCallHistory, hasLength(1));
  });
}
