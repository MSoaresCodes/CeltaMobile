import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/infraestructure/infrastructure.dart';
import 'package:celta_inventario/features/home/data/datasource/datasource.dart';
import 'package:celta_inventario/features/home/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late IFavoriteModulesDatasource sut;
  late MockBox mockBox;
  late List<Modules> localModules;

  setUp(() {
    mockBox = MockBox();
    sut = LocalFavoriteModulesDatasource(mockBox);

    localModules = [Modules.values[0], Modules.values[1], Modules.values[2]];
  });

  test('loads no group favorites when only module favorites exist', () async {
    when(() => mockBox.get('favorite_module_groups')).thenReturn(null);
    when(
      () => mockBox.get(DatabaseConstants.favoriteModules.name),
    ).thenReturn(localModules.map((module) => module.name).toList());

    expect(sut.loadFavoriteGroups(), isEmpty);
    expect(await sut.load(), localModules);
  });

  test('loads saved group names as enums in their pinned order', () {
    when(
      () => mockBox.get('favorite_module_groups'),
    ).thenReturn(['operations', 'unknown', 'stock']);

    expect(sut.loadFavoriteGroups(), [
      HomeModuleGroup.operations,
      HomeModuleGroup.stock,
    ]);
  });

  test('pins a newly favorited group first', () async {
    when(() => mockBox.get('favorite_module_groups')).thenReturn(['stock']);
    const saved = ['operations', 'stock'];
    when(
      () => mockBox.put('favorite_module_groups', saved),
    ).thenAnswer((_) async {});

    expect(await sut.toggleFavoriteGroup(HomeModuleGroup.operations), [
      HomeModuleGroup.operations,
      HomeModuleGroup.stock,
    ]);
    verify(() => mockBox.put('favorite_module_groups', saved)).called(1);
  });

  test('removes a previously favorited group', () async {
    when(
      () => mockBox.get('favorite_module_groups'),
    ).thenReturn(['operations', 'stock']);
    const saved = ['stock'];
    when(
      () => mockBox.put('favorite_module_groups', saved),
    ).thenAnswer((_) async {});

    expect(await sut.toggleFavoriteGroup(HomeModuleGroup.operations), [
      HomeModuleGroup.stock,
    ]);
    verify(() => mockBox.put('favorite_module_groups', saved)).called(1);
  });

  group('load', () {
    test('should return correct values', () async {
      // ARRANGE
      when(
        () => mockBox.get(DatabaseConstants.favoriteModules.name),
      ).thenReturn(localModules.map((e) => e.name).toList());

      // ACT
      final result = await sut.load();
      expect(result, localModules);

      // ASSERT
      verify(
        () => mockBox.get(DatabaseConstants.favoriteModules.name),
      ).called(1);
    });
    test('should throw an exception', () async {
      // ARRANGE
      final error = Exception();
      when(
        () => mockBox.get(DatabaseConstants.favoriteModules.name),
      ).thenThrow(error);

      // ACT
      final result = sut.load();
      expect(result, throwsA(error));

      // ASSERT
      verify(
        () => mockBox.get(DatabaseConstants.favoriteModules.name),
      ).called(1);
    });
  });

  group('update', () {
    test(
      'should add a new module when pass one that doesnt exists in the local list',
      () async {
        // ARRANGE
        when(
          () => mockBox.get(
            DatabaseConstants.favoriteModules.name,
            defaultValue: any(named: 'defaultValue'),
          ),
        ).thenReturn(localModules.map((e) => e.name).toList());
        when(() => mockBox.put(any(), any())).thenAnswer((_) async {});

        // ACT
        final newModule = Modules.values[3];
        final updatedModules = [...localModules, newModule];
        expect(await sut.toggle(newModule), updatedModules);

        // ASSERT
        verify(
          () => mockBox.put(
            DatabaseConstants.favoriteModules.name,
            updatedModules.map((e) => e.name).toList(),
          ),
        );
      },
    );
    test(
      'should remove when pass a module that already exists in the local list',
      () async {
        // ARRANGE
        when(
          () => mockBox.get(DatabaseConstants.favoriteModules.name),
        ).thenReturn(localModules.map((e) => e.name).toList());
        when(() => mockBox.put(any(), any())).thenAnswer((_) async {});

        // ACT
        final newModule = Modules.values[0];
        await sut.toggle(newModule);

        // ASSERT
        verify(
          () => mockBox.put(
            DatabaseConstants.favoriteModules.name,
            [...localModules..remove(newModule)].map((e) => e.name).toList(),
          ),
        );
      },
    );
  });
}
