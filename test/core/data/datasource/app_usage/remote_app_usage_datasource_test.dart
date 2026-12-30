import 'package:celta_inventario/core/data/datasource/app_usage/app_usage.dart';
import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:faker/faker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late IRemoteAppUsageDatasource sut;

  late MockSupabaseDatabaseService database;

  late List<AppUsageModel> appUsageModels;
  late List<GroupedUsageModel> groupedUsageModels;
  late LoadAppUsageParams params;

  void initEntities() {
    appUsageModels = [
      EntityFactory.makeAppUsageEntity(),
      EntityFactory.makeAppUsageEntity(),
      EntityFactory.makeAppUsageEntity(),
    ].map((e) => AppUsageModel.fromEntity(e)).toList();
    groupedUsageModels = [
      EntityFactory.makeGroupedUsageEntity(),
      EntityFactory.makeGroupedUsageEntity(),
      EntityFactory.makeGroupedUsageEntity(),
    ].map((e) => GroupedUsageModel.fromEntity(e)).toList();
    params = LoadAppUsageParams(
      startDate: faker.date.dateTime(),
      endDate: faker.date.dateTime(),
      enterpriseId: faker.randomGenerator.integer(100),
    );
  }

  void initSut() {
    sut = RemoteAppUsageDatasource(database);
  }

  void initInjections() {
    database = MockSupabaseDatabaseService();
  }

  setUp(() {
    initEntities();
    initInjections();
    initSut();
  });

  Future<List> report(String function) => database.rpc<List>(
    function,
    params: {
      'p_enterprise_id': params.enterpriseId,
      'p_start_date': params.startDate.toIso8601String(),
      'p_end_date': params.endDate.toIso8601String(),
    },
  );

  group('load', () {
    Future<List> request() => report('get_app_usage_report');
    test('forwards filters and maps rows', () async {
      when(
        request,
      ).thenAnswer((_) async => appUsageModels.map((e) => e.toJson()).toList());
      expect(await sut.load(params), appUsageModels);
      verify(request).called(1);
    });
    test('returns an empty report for no rows', () async {
      when(request).thenAnswer((_) async => []);
      expect(await sut.load(params), isEmpty);
    });
    test('propagates RPC failures', () async {
      when(request).thenThrow(StateError('offline'));
      await expectLater(sut.load(params), throwsStateError);
    });
  });
  group('loadGroupedByEnterprise', () {
    Future<List> request() => report('get_app_usage_report_grouped');
    test('forwards filters and maps rows', () async {
      when(request).thenAnswer(
        (_) async => groupedUsageModels.map((e) => e.toJson()).toList(),
      );
      expect(await sut.loadGroupedByEnterprise(params), groupedUsageModels);
      verify(request).called(1);
    });
    test('returns an empty report for no rows', () async {
      when(request).thenAnswer((_) async => []);
      expect(await sut.loadGroupedByEnterprise(params), isEmpty);
    });
    test('propagates RPC failures', () async {
      when(request).thenThrow(StateError('offline'));
      await expectLater(sut.loadGroupedByEnterprise(params), throwsStateError);
    });
  });
  group('insert', () {
    Future<void> request() => database.rpc<void>(
      'batch_increment_app_usage',
      params: {'p_usage_data': appUsageModels.map((e) => e.toJson()).toList()},
    );
    test('sends the entire batch once', () async {
      when(request).thenAnswer((_) async {});
      await sut.insert(appUsageModels);
      verify(request).called(1);
    });
    test('propagates failures without retrying', () async {
      when(request).thenThrow(StateError('offline'));
      await expectLater(sut.insert(appUsageModels), throwsStateError);
      verify(request).called(1);
    });
  });
}
