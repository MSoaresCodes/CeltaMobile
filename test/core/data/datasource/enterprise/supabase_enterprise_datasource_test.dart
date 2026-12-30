import 'package:celta_inventario/core/data/datasource/enterprise/enterprise.dart';
import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/utils/utils.dart';
import 'package:faker/faker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late SupabaseEnterpriseDatasource sut;

  late MockSupabaseDatabaseService database;

  late EnterpriseEntity enterpriseEntity;

  void initEntities() {
    enterpriseEntity = EntityFactory.makeEnterpriseEntity();
  }

  void initSut() {
    sut = SupabaseEnterpriseDatasource(database);
  }

  void initInjections() {
    database = MockSupabaseDatabaseService();
  }

  Future<Map?> lookup() => database.rpc<Map?>(
    'get_enterprise_by_name',
    params: {
      'p_enterprise_name': enterpriseEntity.name
          .toLowerCase()
          .removeWhiteSpaces(),
    },
  );
  Future<Object?> modules(String name) => database.rpc<Object?>(
    'get_enabled_modules_for_enterprise',
    params: {'p_enterprise_name': name},
  );
  setUp(() {
    initEntities();
    initInjections();
    initSut();
  });

  group('getEnterpriseByName', () {
    test('should behave correctly on success', () async {
      when(lookup).thenAnswer(
        (_) async =>
            SupabaseEnterpriseModel.fromEntity(enterpriseEntity).toJson(),
      );
      final result = await sut.getEnterpriseByName(
        " ${enterpriseEntity.name} ".toUpperCase(),
      );

      expect(
        result,
        SupabaseEnterpriseModel.fromEntity(
          enterpriseEntity.copyWith(annulWorkingUrl: true),
        ),
      );
      verify(lookup).called(1);
    });
    test('should return null when return null from database', () async {
      when(lookup).thenAnswer((_) async => null);

      final result = await sut.getEnterpriseByName(enterpriseEntity.name);

      expect(result, isNull);
    });

    test('Should rethrow the error', () async {
      when(lookup).thenThrow(Exception());

      final result = sut.getEnterpriseByName(enterpriseEntity.name);

      expect(result, throwsA(isA<Exception>()));
    });
  });

  group("Get enabled modules by cnpj", () {
    test("Should behave correctly on success", () async {
      final enterprises = [
        EntityFactory.makeEnabledModulesByCnpjEntity(),
        EntityFactory.makeEnabledModulesByCnpjEntity(),
        EntityFactory.makeEnabledModulesByCnpjEntity(),
      ];

      when(() => modules(enterprises.first.name)).thenAnswer(
        (_) async => enterprises
            .map((e) => EnabledModulesByCnpjModel.fromEntity(e).toJson())
            .toList(),
      );

      final response = await sut.getEnabledModulesByEnterpriseName(
        enterprises.first.name,
      );

      expect(
        response,
        enterprises
            .map((e) => EnabledModulesByCnpjModel.fromEntity(e))
            .toList(),
      );

      verify(() => modules(enterprises.first.name)).called(1);
    });
    test('returns no modules for an unexpected response', () async {
      when(() => modules(enterpriseEntity.name)).thenAnswer((_) async => false);
      expect(
        await sut.getEnabledModulesByEnterpriseName(enterpriseEntity.name),
        isEmpty,
      );
    });
  });
  group("create sub enterprises", () {
    test("Should behave correctly on success", () async {
      final subEnterprisesModels = [
        EntityFactory.makeSubEnterpriseEntity(),
        EntityFactory.makeSubEnterpriseEntity(),
        EntityFactory.makeSubEnterpriseEntity(),
      ].map((e) => SupabaseSubEnterpriseModel.fromEntity(e)).toList();
      final enterpriseIdInSupabase = faker.randomGenerator.integer(100);

      Future<void> request() => database.rpc<void>(
        'insert_sub_enterprises',
        params: {
          'p_enterprise_id': enterpriseIdInSupabase,
          'p_sub_enterprises': subEnterprisesModels
              .map((e) => e.toJson())
              .toList(),
        },
      );
      when(request).thenAnswer((_) async {});
      await sut.createSubEnterprises(
        subEnterprisesModels,
        enterpriseIdInSupabase,
      );
      verify(request).called(1);
    });
  });
  test('getEnabledModulesByEnterpriseName propagates RPC failures', () async {
    when(() => modules(enterpriseEntity.name)).thenThrow(StateError('offline'));
    await expectLater(
      sut.getEnabledModulesByEnterpriseName(enterpriseEntity.name),
      throwsStateError,
    );
  });
  test('createSubEnterprises sends an empty batch once on failure', () async {
    Future<void> request() => database.rpc<void>(
      'insert_sub_enterprises',
      params: {'p_enterprise_id': 1, 'p_sub_enterprises': []},
    );
    when(request).thenAnswer((_) async => throw StateError('offline'));
    await expectLater(sut.createSubEnterprises([], 1), throwsStateError);
    verify(request).called(1);
  });
}
