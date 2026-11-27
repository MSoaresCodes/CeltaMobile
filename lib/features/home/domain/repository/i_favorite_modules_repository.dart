import 'package:celta_inventario/core/domain/entities/entities.dart';
import 'package:celta_inventario/features/home/domain/entities/entities.dart';

abstract class IFavoriteModulesRepository {
  Future<List<Modules>> toggle(Modules module);
  Future<List<Modules>> load();
  List<HomeModuleGroup> loadFavoriteGroups();
  Future<List<HomeModuleGroup>> toggleFavoriteGroup(HomeModuleGroup group);
}
