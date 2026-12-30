import 'dart:async';

import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/providers/supabase/supabase.dart';
import 'package:celta_inventario/features/enterprise_manager/presentation/controllers/controllers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  test(
    'authManagerState follows login and logout and cancels its subscription',
    () async {
      final events = StreamController<SupabaseUserEntity?>();
      addTearDown(events.close);
      final auth = MockSupabaseAuthService();
      when(() => auth.onAuthStateChange).thenAnswer((_) => events.stream);
      final container = ProviderContainer.test(
        overrides: [supabaseAuthServiceProvider.overrideWithValue(auth)],
      );
      final subscription = container.listen(
        authManagerStateProvider,
        (_, _) {},
      );
      final user = EntityFactory.makeSupabaseUserEntity(
        email: 'admin@example.com',
      );
      events.add(user);
      expect(await container.read(authManagerStateProvider.future), same(user));
      events.add(null);
      await container.pump();
      expect(container.read(authManagerStateProvider).requireValue, isNull);
      subscription.close();
      await container.pump();
      expect(events.hasListener, isFalse);
    },
  );
}
