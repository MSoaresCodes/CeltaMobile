import 'package:celta_inventario/core/data/datasource/user_session/user_session.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:faker/faker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late ISupabaseUserSessionDatasource sut;

  late MockSupabaseDatabaseService database;

  late String userName;
  late DeviceType deviceType;
  late int firebaseEnterpriseId;
  late String? fcmToken;
  late String appVersion;
  late String installationId;

  void initEntities() {
    userName = faker.internet.userName();
    deviceType = DeviceType
        .values[faker.randomGenerator.integer(DeviceType.values.length)];
    firebaseEnterpriseId = faker.randomGenerator.integer(100);
    fcmToken = faker.guid.guid();
    appVersion = faker.lorem.word();
    installationId = faker.guid.guid();
  }

  void initSut() {
    sut = SupabaseUserSessionDatasource(database);
  }

  void initInjections() {
    database = MockSupabaseDatabaseService();
  }

  Future<void> handle() => database.rpc<void>(
    'handle_user_session_v2',
    params: {
      'p_user_name': userName,
      'p_device_type': deviceType.name.toLowerCase(),
      'p_enterprise_id': firebaseEnterpriseId,
      'p_fcm_token': fcmToken,
      'p_app_version': appVersion,
      'p_installation_id': installationId,
    },
  );
  Future<void> remove() => database.rpc<void>(
    'delete_user_session_v2',
    params: {'p_installation_id': installationId},
  );
  setUp(() {
    initEntities();
    initInjections();
    initSut();
    when(handle).thenAnswer((_) async {});
    when(remove).thenAnswer((_) async {});
  });

  group('handleUserSession', () {
    test('should behave correctly on success', () async {
      await sut.handleUserSession(
        userName: userName,
        deviceType: deviceType,
        firebaseEnterpriseId: firebaseEnterpriseId,
        fcmToken: fcmToken,
        appVersion: appVersion,
        installationId: installationId,
      );

      verify(handle).called(1);
    });
    test('should rethrow the error', () async {
      final error = Exception(faker.lorem.sentence());
      when(handle).thenThrow(error);

      final result = sut.handleUserSession(
        userName: userName,
        deviceType: deviceType,
        firebaseEnterpriseId: firebaseEnterpriseId,
        fcmToken: fcmToken,
        appVersion: appVersion,
        installationId: installationId,
      );

      await expectLater(result, throwsA(same(error)));
    });
  });
  group('removeUserSession', () {
    test('should behave correctly on success', () async {
      await sut.removeUserSession(installationId: installationId);

      verify(remove).called(1);
    });
    test('should rethrow the error', () async {
      final error = Exception(faker.lorem.sentence());
      when(remove).thenThrow(error);

      final result = sut.removeUserSession(installationId: installationId);

      await expectLater(result, throwsA(same(error)));
    });
  });
  test('handleUserSession preserves a missing notification token', () async {
    fcmToken = null;
    when(handle).thenAnswer((_) async {});
    await sut.handleUserSession(
      userName: userName,
      deviceType: deviceType,
      firebaseEnterpriseId: firebaseEnterpriseId,
      fcmToken: null,
      appVersion: appVersion,
      installationId: installationId,
    );
    verify(handle).called(1);
  });
  test(
    'removeUserSession sends the exact installation ID even when empty',
    () async {
      installationId = '';
      when(remove).thenAnswer((_) async {});
      await sut.removeUserSession(installationId: installationId);
      verify(remove).called(1);
    },
  );
}
