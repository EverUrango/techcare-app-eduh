import '../database/app_database.dart';
import '../models/category.dart';

/// Repositorio de categorías de equipos.
/// Encapsula las operaciones de acceso a datos para las categorías.
class CategoryRepository {
  final AppDatabase _db = AppDatabase.instance;

  Future<List<EquipmentCategory>> obtenerTodas() =>
      _db.obtenerCategorias();

  Future<void> insertar(EquipmentCategory categoria) =>
      _db.insertarCategoria(categoria);

  Future<void> eliminar(String id) =>
      _db.eliminarCategoria(id);
}
