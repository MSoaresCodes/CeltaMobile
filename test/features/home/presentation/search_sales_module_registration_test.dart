import 'package:celta_inventario/core/data/models/enterprise/enterprise.dart';
import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/home/domain/entities/entities.dart';
import 'package:celta_inventario/features/home/presentation/pages/components/components.dart';
import 'package:celta_inventario/localization/localization.dart';
import 'package:celta_inventario/routing/routing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'searchSales has a Home button, enterprise route and localized label',
    () {
      final button = ButtonsByModuleItems.buttonByModule[Modules.searchSales];
      expect(HomeModuleGroup.inquiries.modules, contains(Modules.searchSales));
      expect(button?.module, Modules.searchSales);
      expect(button?.route, Routes.searchSales);
      expect(button?.passEnterpriseToNextRoute, isTrue);
      expect(
        lookupAppLocalizations(
          const Locale('pt'),
        ).moduleName(Modules.searchSales),
        'Consulta de vendas',
      );
    },
  );

  test('enterprise configuration reads and persists the searchSales key', () {
    final config = EnabledModulesByCnpjModel.fromJson(const {
      'id_from_erp': 42,
      'cnpj_number': '11222333000181',
      'name': 'Test enterprise',
      'enabled_modules': ['searchSales'],
    });

    expect(config.enabledModules, [Modules.searchSales]);
    expect(config.toJson()['enabled_modules'], ['searchSales']);
  });
}
