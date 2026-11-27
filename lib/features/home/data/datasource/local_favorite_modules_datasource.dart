import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/core/infraestructure/infrastructure.dart';
import 'package:celta_inventario/features/home/data/datasource/datasource.dart';
import 'package:celta_inventario/features/home/domain/entities/entities.dart';
import 'package:hive/hive.dart';

class LocalFavoriteModulesDatasource implements IFavoriteModulesDatasource {
  static const _favoriteGroupsKey = 'favorite_module_groups';

  final Box box;
  LocalFavoriteModulesDatasource(this.box);

  @override
  List<HomeModuleGroup> loadFavoriteGroups() {
    final names = box.get(_favoriteGroupsKey) as List? ?? const [];
    final byName = {
      for (final group in HomeModuleGroup.values) group.name: group,
    };
    return names.map((name) => byName[name]).nonNulls.toList();
  }

  @override
  Future<List<HomeModuleGroup>> toggleFavoriteGroup(
    HomeModuleGroup group,
  ) async {
    final favorites = loadFavoriteGroups();
    if (!favorites.remove(group)) {
      favorites.insert(0, group);
    }
    await box.put(
      _favoriteGroupsKey,
      favorites.map((group) => group.name).toList(),
    );
    return favorites;
  }

  @override
  Future<List<Modules>> toggle(Modules module) async {
    final localModules = await load();

    if (localModules.contains(module)) {
      localModules.remove(module);
    } else {
      localModules.add(module);
    }
    await _saveModules(localModules);
    return localModules;
  }

  @override
  Future<List<Modules>> load() async {
    final response = await box.get(DatabaseConstants.favoriteModules.name);

    if (response == null) {
      return [];
    } else {
      return (response as List)
          .map((e) => Modules.values.firstWhere((element) => element.name == e))
          .toList();
    }
  }

  Future<void> _saveModules(List<Modules> modules) async {
    await box.put(
      DatabaseConstants.favoriteModules.name,
      modules.map((e) => e.name).toList(),
    );
  }
}
