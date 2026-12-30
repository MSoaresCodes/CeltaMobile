import 'package:celta_inventario/features/enterprise_manager/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../mocks/mocks.dart';

void main() {
  for (final flag in [true, false]) {
    test(
      'preserves payAllModules=$flag and saved permissions through JSON',
      () {
        final entity = EntityFactory.makeEnterprisePermissionEntity(
          payAllModules: flag,
        );
        final model = EnterprisePermissionModel.fromEntity(entity);
        expect(model.payAllModules, flag);
        final json = model.toJson();
        expect(json['pay_all_modules'], flag);
        final decoded = EnterprisePermissionModel.fromJson(json);
        expect(decoded.payAllModules, flag);
        expect(decoded.toEntity(), entity);
      },
    );
  }

  test('missing and null flags default to false and affect equality', () {
    final model = EnterprisePermissionModel.fromEntity(
      EntityFactory.makeEnterprisePermissionEntity(payAllModules: true),
    );
    final json = model.toJson()..remove('pay_all_modules');
    final legacy = EnterprisePermissionModel.fromJson(json);
    expect(legacy.payAllModules, isFalse);
    expect(legacy, isNot(model));
    expect(legacy.toEntity(), isNot(model.toEntity()));
    json['pay_all_modules'] = null;
    expect(EnterprisePermissionModel.fromJson(json), legacy);
  });
}
