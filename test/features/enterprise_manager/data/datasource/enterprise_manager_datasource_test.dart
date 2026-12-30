import 'package:celta_inventario/features/enterprise_manager/data/datasource/datasource.dart';
import 'package:celta_inventario/features/enterprise_manager/data/models/models.dart';
import 'package:celta_inventario/features/enterprise_manager/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:faker/faker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late EnterpriseManagerDatasource sut;

  late MockSupabaseDatabaseService database;

  late EnterprisePermissionEntity enterprisePermissionEntity;
  late String enterpriseName;
  late String remoteHttpUrl;
  late String remoteHttpsUrl;
  late String localHttpUrl;
  late String localHttpsUrl;
  late List<SubEnterpriseModel> subEnterprises;
  late int enterpriseId;
  late List<UpdateModulePermissionModel> permissions;

  void initSut() {
    sut = EnterpriseManagerDatasource(database);
  }

  void initInjections() {
    database = MockSupabaseDatabaseService();
  }

  Future<List?> all() => database.rpc<List?>('get_enterprise_permissions');
  Future<Object?> byId() => database.rpc<Object?>(
    'get_enterprise_permissions',
    params: {'p_enterprise_id': enterpriseId},
  );
  void initEntities() {
    enterprisePermissionEntity = EntityFactory.makeEnterprisePermissionEntity();

    enterpriseName = faker.company.name();
    remoteHttpUrl = faker.internet.httpUrl();
    remoteHttpsUrl = faker.internet.httpsUrl();
    localHttpUrl = faker.internet.httpUrl();
    localHttpsUrl = faker.internet.httpsUrl();
    subEnterprises = [
      SubEnterpriseModel(
        cnpj: faker.randomGenerator.integer(14).toString(),
        name: faker.company.name(),
        personalizedCode: faker.randomGenerator.integer(100).toString(),
        id: faker.randomGenerator.integer(100),
      ),
      SubEnterpriseModel(
        cnpj: faker.randomGenerator.integer(14).toString(),
        name: faker.company.name(),
        personalizedCode: faker.randomGenerator.integer(100).toString(),
        id: faker.randomGenerator.integer(100),
      ),
      SubEnterpriseModel(
        cnpj: faker.randomGenerator.integer(14).toString(),
        name: faker.company.name(),
        personalizedCode: faker.randomGenerator.integer(100).toString(),
        id: faker.randomGenerator.integer(100),
      ),
    ];
    enterpriseId = faker.randomGenerator.integer(100);
    permissions = [
      UpdateModulePermissionModel(
        moduleId: faker.randomGenerator.integer(100),
        isEnabled: faker.randomGenerator.boolean(),
        subEnterpriseId: faker.randomGenerator.integer(100),
      ),
    ];
  }

  setUp(() {
    initEntities();
    initInjections();
    initSut();
    final rows = [
      EnterprisePermissionModel.fromEntity(enterprisePermissionEntity).toJson(),
    ];
    when(all).thenAnswer((_) async => rows);
    when(byId).thenAnswer((_) async => rows);
  });

  group('Get all enterprises permissions', () {
    test('should behave correctly', () async {
      final result = await sut.getEnterprisePermissions();

      expect(result, [
        EnterprisePermissionModel.fromEntity(enterprisePermissionEntity),
      ]);

      verify(all).called(1);
    });
    test('returns an empty list for null', () async {
      when(all).thenAnswer((_) async => null);
      expect(await sut.getEnterprisePermissions(), isEmpty);
    });
  });
  group('Get enterprises permissions by id', () {
    test('should behave correctly', () async {
      final result = await sut.getEnterprisePermissionsById(enterpriseId);

      expect(
        result,
        EnterprisePermissionModel.fromEntity(enterprisePermissionEntity),
      );

      verify(byId).called(1);
    });
    test('returns null when the ID has no rows', () async {
      when(byId).thenAnswer((_) async => []);
      expect(await sut.getEnterprisePermissionsById(enterpriseId), isNull);
    });
  });

  group("Create enterprise with sub enterprises", () {
    test("Should behave correctly on success", () async {
      Future<void> request() => database.rpc<void>(
        'create_enterprise_with_sub_enterprises',
        params: {
          'p_enterprise_name': enterpriseName.toLowerCase().removeWhiteSpaces(),
          'p_remote_http_url': remoteHttpUrl.toLowerCase().removeWhiteSpaces(),
          'p_remote_https_url': remoteHttpsUrl
              .toLowerCase()
              .removeWhiteSpaces(),
          'p_local_http_url': localHttpUrl.toLowerCase().removeWhiteSpaces(),
          'p_local_https_url': localHttpsUrl.toLowerCase().removeWhiteSpaces(),
          'p_sub_enterprises': subEnterprises.map((e) => e.toJson()).toList(),
        },
      );
      when(request).thenAnswer((_) async {});
      await sut.createEnterpriseWithSubEnterprises(
        enterpriseName: "${enterpriseName.toUpperCase()} ",
        remoteHttpUrl: "${remoteHttpUrl.toUpperCase()} ",
        localHttpUrl: "${localHttpUrl.toUpperCase()} ",
        localHttpsUrl: "${localHttpsUrl.toUpperCase()} ",
        remoteHttpsUrl: "${remoteHttpsUrl.toUpperCase()} ",
        subEnterprises: subEnterprises,
      );
      verify(request).called(1);
    });
  });
  group("Update module permissions", () {
    for (final flag in <bool?>[true, false, null]) {
      test('builds RPC parameters for payAllModules=$flag', () async {
        Future<void> request() => database.rpc<void>(
          'update_module_permission',
          params: {
            'p_enterprise_id': enterpriseId,
            'p_remote_http_url': remoteHttpUrl
                .toLowerCase()
                .removeWhiteSpaces(),
            'p_remote_https_url': remoteHttpsUrl
                .toLowerCase()
                .removeWhiteSpaces(),
            'p_local_http_url': localHttpUrl.toLowerCase().removeWhiteSpaces(),
            'p_local_https_url': localHttpsUrl
                .toLowerCase()
                .removeWhiteSpaces(),
            'p_permissions_payload': permissions
                .map((e) => e.toJson())
                .toList(),
            'p_pay_all_modules': ?flag,
          },
        );
        when(request).thenAnswer((_) async {});
        await sut.updateUrlAndPermissions(
          payAllModules: flag,
          enterpriseId: enterpriseId,
          permissions: permissions,
          remoteHttpUrl: remoteHttpUrl,
          remoteHttpsUrl: remoteHttpsUrl,
          localHttpUrl: localHttpUrl,
          localHttpsUrl: localHttpsUrl,
        );
        verify(request).called(1);
      });
    }
  });
  test('getEnterprisePermissions propagates failures', () async {
    when(all).thenThrow(StateError('offline'));
    await expectLater(sut.getEnterprisePermissions(), throwsStateError);
  });
  test('getEnterprisePermissionsById propagates failures', () async {
    when(byId).thenThrow(StateError('offline'));
    await expectLater(
      sut.getEnterprisePermissionsById(enterpriseId),
      throwsStateError,
    );
  });
  for (final create in [true, false]) {
    test(
      create
          ? 'createEnterpriseWithSubEnterprises propagates failure with empty branches'
          : 'updateUrlAndPermissions propagates failure with empty permissions',
      () async {
        Future<void> request() => database.rpc<void>(
          create
              ? 'create_enterprise_with_sub_enterprises'
              : 'update_module_permission',
          params: {
            if (create) 'p_enterprise_name': 'test' else 'p_enterprise_id': 1,
            'p_remote_http_url': 'url',
            'p_remote_https_url': null,
            'p_local_http_url': null,
            'p_local_https_url': null,
            if (create)
              'p_sub_enterprises': []
            else
              'p_permissions_payload': [],
          },
        );
        when(request).thenAnswer((_) async => throw StateError('offline'));
        await expectLater(
          create
              ? sut.createEnterpriseWithSubEnterprises(
                  enterpriseName: 'test',
                  remoteHttpUrl: 'url',
                  remoteHttpsUrl: null,
                  localHttpUrl: null,
                  localHttpsUrl: null,
                  subEnterprises: [],
                )
              : sut.updateUrlAndPermissions(
                  enterpriseId: 1,
                  remoteHttpUrl: 'url',
                  remoteHttpsUrl: null,
                  localHttpUrl: null,
                  localHttpsUrl: null,
                  permissions: [],
                ),
          throwsStateError,
        );
        verify(request).called(1);
      },
    );
  }
}
