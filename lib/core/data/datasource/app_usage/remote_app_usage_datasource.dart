import 'package:celta_inventario/core/data/datasource/app_usage/app_usage.dart';
import 'package:celta_inventario/core/data/models/models.dart';
import 'package:celta_inventario/core/domain/contracts/contracts.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:flutter/foundation.dart';

class RemoteAppUsageDatasource implements IRemoteAppUsageDatasource {
  final SupabaseDatabaseService _supabase;

  RemoteAppUsageDatasource(this._supabase);

  @override
  Future<void> insert(List<AppUsageModel> model) async {
    await _supabase.rpc<void>(
      'batch_increment_app_usage',
      params: {'p_usage_data': model.map((e) => e.toJson()).toList()},
    );
  }

  @override
  Future<List<AppUsageModel>> load(LoadAppUsageParams params) async {
    final result = await _supabase.rpc<List>(
      'get_app_usage_report',
      params: {
        'p_enterprise_id': params.enterpriseId,
        'p_start_date': params.startDate.toIso8601String(),
        'p_end_date': params.endDate.toIso8601String(),
      },
    );

    return result.map((e) => AppUsageModel.fromJson(e)).toList();
  }

  @override
  Future<List<GroupedUsageModel>> loadGroupedByEnterprise(
    LoadAppUsageParams params,
  ) async {
    final result = await _supabase.rpc<List>(
      'get_app_usage_report_grouped',
      params: {
        'p_enterprise_id': params.enterpriseId,
        'p_start_date': params.startDate.toIso8601String(),
        'p_end_date': params.endDate.toIso8601String(),
      },
    );
    return await compute(_parseGroupedUsages, result);
  }
}

List<GroupedUsageModel> _parseGroupedUsages(List response) {
  return (response).map((e) => GroupedUsageModel.fromJson(e)).toList();
}
