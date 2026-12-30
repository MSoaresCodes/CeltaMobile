import 'package:celta_inventario/core/data/datasource/enterprise/enterprise.dart';
import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/features/auth/data/models/models.dart';
import 'package:celta_inventario/features/enterprise_manager/data/models/models.dart';
import 'package:celta_inventario/features/enterprise_manager/data/repositories/repositories.dart';
import 'package:celta_inventario/features/enterprise_manager/domain/entities/entities.dart';
import 'package:faker/faker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

class SoapUrlValidationDatasourceSpy extends Mock
    implements ISoapUrlValidationDatasource {}

void main() {
  late EnterpriseManagerRepositoryImpl sut;

  late EnterpriseManagerDatasourceSpy enterpriseManagerDatasource;
  late SoapLoginDatasourceSpy soapLoginDatasource;
  late SoapEnterpriseDatasourceSpy soapEnterpriseDatasource;
  late SoapUrlValidationDatasourceSpy soapUrlValidationDatasource;

  late List<EnterprisePermissionEntity> enterprisePermissionEntities;
  late String enterpriseName;
  late String remoteHttpUrl;
  late String remoteHttpsUrl;
  late String localHttpUrl;
  late String localHttpsUrl;
  late String workingUrl;
  late String userName;
  late String password;
  late int enterpriseId;
  late List<UpdateModulePermissionModel> permissions;

  void initSut() {
    sut = EnterpriseManagerRepositoryImpl(
      enterpriseManagerDatasource: enterpriseManagerDatasource,
      soapLoginDatasource: soapLoginDatasource,
      soapEnterpriseDatasource: soapEnterpriseDatasource,
      soapUrlValidationDatasource: soapUrlValidationDatasource,
    );
  }

  void initInjections() {
    enterpriseManagerDatasource = EnterpriseManagerDatasourceSpy();
    soapLoginDatasource = SoapLoginDatasourceSpy();
    soapEnterpriseDatasource = SoapEnterpriseDatasourceSpy();
    soapUrlValidationDatasource = SoapUrlValidationDatasourceSpy();
  }

  void mockSuccess() {
    when(enterpriseManagerDatasource.getEnterprisePermissions).thenAnswer(
      (_) async => enterprisePermissionEntities
          .map((e) => EnterprisePermissionModel.fromEntity(e))
          .toList(),
    );
    when(
      () => soapUrlValidationDatasource.findWorkingUrl([
        remoteHttpUrl,
        remoteHttpsUrl,
        localHttpUrl,
        localHttpsUrl,
      ]),
    ).thenAnswer((_) async => workingUrl);
  }

  void initEntities() {
    enterprisePermissionEntities = [
      EntityFactory.makeEnterprisePermissionEntity(payAllModules: true),
      EntityFactory.makeEnterprisePermissionEntity(),
      EntityFactory.makeEnterprisePermissionEntity(),
    ];

    enterpriseName = faker.company.name();
    remoteHttpUrl = faker.internet.httpUrl();
    remoteHttpsUrl = faker.internet.httpsUrl();
    localHttpUrl = faker.internet.httpUrl();
    localHttpsUrl = faker.internet.httpsUrl();
    userName = faker.internet.userName();
    password = faker.internet.password();
    workingUrl = faker.internet.httpUrl();
    enterpriseId = faker.randomGenerator.integer(100);
    permissions = [
      UpdateModulePermissionModel(
        moduleId: faker.randomGenerator.integer(100),
        isEnabled: faker.randomGenerator.boolean(),
      ),
      UpdateModulePermissionModel(
        moduleId: faker.randomGenerator.integer(100),
        isEnabled: faker.randomGenerator.boolean(),
      ),
      UpdateModulePermissionModel(
        moduleId: faker.randomGenerator.integer(100),
        isEnabled: faker.randomGenerator.boolean(),
      ),
    ];
  }

  setUp(() {
    initEntities();
    initInjections();
    initSut();
    mockSuccess();
  });

  group('Get all enterprise permissions', () {
    test('should behave correctly on success', () async {
      final response = await sut.getAllEnterprisePermissions();

      expect(response, enterprisePermissionEntities);
      verify(() => enterpriseManagerDatasource.getEnterprisePermissions());
      verifyNoMoreInteractions(enterpriseManagerDatasource);
    });
  });
  group('Get enterprise permissions by id', () {
    test('should behave correctly on success', () async {
      final id = enterpriseId;
      when(
        () => enterpriseManagerDatasource.getEnterprisePermissionsById(id),
      ).thenAnswer(
        (_) async => EnterprisePermissionModel.fromEntity(
          enterprisePermissionEntities.first,
        ),
      );
      final response = await sut.getEnterprisePermissionsById(id);

      expect(response, enterprisePermissionEntities.first);
      verify(
        () => enterpriseManagerDatasource.getEnterprisePermissionsById(id),
      );
      verifyNoMoreInteractions(enterpriseManagerDatasource);
    });
  });

  group("Create enterprise", () {
    test("Should behave correctly", () async {
      final user = UserModel(
        name: userName,
        enterpriseName: enterpriseName,
        AccessKey: faker.guid.guid(),
        CrossIdentity_Usuario: faker.guid.guid(),
        CodigoInterno_Usuario: faker.randomGenerator.integer(100),
      );
      soapLoginDatasource.mockLogin(user);

      List<SoapEnterpriseModel> enterprises = [
        SoapEnterpriseModel.fromEntity(EntityFactory.makeEnterpriseEntity()),
        SoapEnterpriseModel.fromEntity(EntityFactory.makeEnterpriseEntity()),
        SoapEnterpriseModel.fromEntity(EntityFactory.makeEnterpriseEntity()),
      ];
      soapEnterpriseDatasource.mockGetEnterprises(enterprises);

      Future<void> create() =>
          enterpriseManagerDatasource.createEnterpriseWithSubEnterprises(
            enterpriseName: enterpriseName,
            remoteHttpUrl: remoteHttpUrl,
            remoteHttpsUrl: remoteHttpsUrl,
            localHttpUrl: localHttpUrl,
            localHttpsUrl: localHttpsUrl,
            subEnterprises: enterprises
                .map(
                  (e) => SubEnterpriseModel(
                    cnpj: e.CnpjNumber!,
                    name: e.Name!,
                    personalizedCode: e.PersonalizedCode!,
                    id: e.Code!,
                  ),
                )
                .toList(),
          );
      when(create).thenAnswer((_) async {});
      await sut.createEnterprise(
        enterpriseName: enterpriseName,
        remoteHttpUrl: remoteHttpUrl,
        remoteHttpsUrl: remoteHttpsUrl,
        localHttpUrl: localHttpUrl,
        localHttpsUrl: localHttpsUrl,
        userName: userName,
        password: password,
      );

      verify(
        () => soapLoginDatasource.login(
          workingUrl: workingUrl,
          user: userName,
          password: password,
        ),
      ).called(1);

      verify(
        () => soapEnterpriseDatasource.getEnterprises(
          workingUrl: workingUrl,
          crossIdentity: user.CrossIdentity_Usuario ?? "",
        ),
      ).called(1);

      verify(create).called(1);
      verify(
        () => soapUrlValidationDatasource.findWorkingUrl([
          remoteHttpUrl,
          remoteHttpsUrl,
          localHttpUrl,
          localHttpsUrl,
        ]),
      ).called(1);
    });
  });

  group('Update module permission', () {
    for (final flag in <bool?>[true, false, null]) {
      test('forwards payAllModules=$flag and permissions', () async {
        Future<void> update() =>
            enterpriseManagerDatasource.updateUrlAndPermissions(
              enterpriseId: enterpriseId,
              permissions: permissions,
              payAllModules: flag,
              remoteHttpUrl: remoteHttpUrl,
              remoteHttpsUrl: remoteHttpsUrl,
              localHttpUrl: localHttpUrl,
              localHttpsUrl: localHttpsUrl,
            );
        when(update).thenAnswer((_) async {});
        await sut.updateModulePermissions(
          payAllModules: flag,
          enterpriseId: enterpriseId,
          permissions: permissions,
          remoteHttpUrl: remoteHttpUrl,
          remoteHttpsUrl: remoteHttpsUrl,
          localHttpUrl: localHttpUrl,
          localHttpsUrl: localHttpsUrl,
        );

        verify(update).called(1);
        verifyNoMoreInteractions(enterpriseManagerDatasource);
      });
    }
  });
  test('getAllEnterprisePermissions preserves empty results', () async {
    when(
      enterpriseManagerDatasource.getEnterprisePermissions,
    ).thenAnswer((_) async => []);
    expect(await sut.getAllEnterprisePermissions(), isEmpty);
  });
  test('getAllEnterprisePermissions propagates failures', () async {
    when(
      enterpriseManagerDatasource.getEnterprisePermissions,
    ).thenThrow(StateError('offline'));
    await expectLater(sut.getAllEnterprisePermissions(), throwsStateError);
  });
  test('getEnterprisePermissionsById preserves missing enterprise', () async {
    when(
      () => enterpriseManagerDatasource.getEnterprisePermissionsById(
        enterpriseId,
      ),
    ).thenAnswer((_) async => null);
    expect(await sut.getEnterprisePermissionsById(enterpriseId), isNull);
  });
  test('getEnterprisePermissionsById propagates failures', () async {
    when(
      () => enterpriseManagerDatasource.getEnterprisePermissionsById(
        enterpriseId,
      ),
    ).thenThrow(StateError('offline'));
    await expectLater(
      sut.getEnterprisePermissionsById(enterpriseId),
      throwsStateError,
    );
  });
  test(
    'createEnterprise excludes null URLs and stops on validation failure',
    () async {
      when(
        () => soapUrlValidationDatasource.findWorkingUrl([remoteHttpUrl]),
      ).thenThrow(StateError('offline'));
      await expectLater(
        sut.createEnterprise(
          enterpriseName: enterpriseName,
          remoteHttpUrl: remoteHttpUrl,
          remoteHttpsUrl: null,
          localHttpUrl: null,
          localHttpsUrl: null,
          userName: userName,
          password: password,
        ),
        throwsStateError,
      );
      verifyZeroInteractions(enterpriseManagerDatasource);
    },
  );
  test('updateModulePermissions does not retry failed writes', () async {
    Future<void> update() =>
        enterpriseManagerDatasource.updateUrlAndPermissions(
          enterpriseId: enterpriseId,
          permissions: [],
          remoteHttpUrl: remoteHttpUrl,
          remoteHttpsUrl: null,
          localHttpUrl: null,
          localHttpsUrl: null,
        );
    when(update).thenAnswer((_) async => throw StateError('offline'));
    await expectLater(
      sut.updateModulePermissions(
        enterpriseId: enterpriseId,
        permissions: [],
        remoteHttpUrl: remoteHttpUrl,
        remoteHttpsUrl: null,
        localHttpUrl: null,
        localHttpsUrl: null,
      ),
      throwsStateError,
    );
    verify(update).called(1);
  });
}
