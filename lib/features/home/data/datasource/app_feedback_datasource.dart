import 'package:celta_inventario/core/data/datasource/user_session/user_session.dart';
import 'package:celta_inventario/features/home/data/datasource/datasource.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppFeedbackDatasource implements IAppFeedbackDatasource {
  AppFeedbackDatasource(this.box, this.session, this.client);
  final Box box;
  final ILocalUserSessionDatasource session;
  final SupabaseClient client;
  static const _pauseKey = 'app_feedback_pause';
  static const _submittedKey = 'app_feedback_submitted';

  @override
  Future<DateTime> installedAt() async {
    const key = 'app_feedback_first_seen';
    final installed = (await PackageInfo.fromPlatform()).installTime;
    if (installed != null) return installed;
    final firstSeen = box.get(key) as DateTime?;
    if (firstSeen != null) return firstSeen;
    final now = DateTime.now();
    await box.put(key, now);
    return now;
  }

  @override
  ({int count, DateTime? until}) readPause() {
    final data = box.get(_pauseKey) as Map?;
    return (
      count: data?['count'] as int? ?? 0,
      until: data?['until'] as DateTime?,
    );
  }

  @override
  Future<void> savePause(int count, DateTime until) =>
      box.put(_pauseKey, {'count': count, 'until': until});

  @override
  Future<bool> hasFeedback() async {
    final cached = box.get(_submittedKey);
    if (cached is bool) return cached;

    final submitted = await _rpc<bool>(
      'has_app_feedback',
      params: {'p_installation_id': await session.getOrCreateInstallationId()},
    );
    await box.put(_submittedKey, submitted);
    return submitted;
  }

  @override
  Future<void> submit(int score, String comment) async {
    await _rpc<void>(
      'submit_app_feedback',
      params: {
        'p_installation_id': await session.getOrCreateInstallationId(),
        'p_score': score,
        'p_comment': comment.trim(),
      },
    );
    await box.put(_submittedKey, true);
  }

  Future<T> _rpc<T>(
    String function, {
    required Map<String, dynamic> params,
  }) async {
    try {
      return await client.rpc<T>(function, params: params);
    } catch (error, stack) {
      if (kDebugMode) {
        final code = error is PostgrestException ? error.code : null;
        debugPrint(
          'Feedback RPC $function failed (${code ?? error.runtimeType})\n$stack',
        );
      }
      rethrow;
    }
  }
}
