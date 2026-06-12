import 'package:flutter/material.dart';
import '../../data/database/app_database.dart';
import '../../data/models/category.dart';

/// ViewModel de la pantalla principal (Home).
/// Gestiona el estado de las categorías y la cantidad de equipos por categoría.
/// Sigue el patrón MVVM usando [ChangeNotifier] con [Provider].
class HomeViewModel extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;

  List<EquipmentCategory> _categorias = [];
  Map<String, int> _cantidadEquipos = {};
  bool _cargando = false;
  String? _error;

  List<EquipmentCategory> get categorias => _categorias;
  Map<String, int> get cantidadEquipos => _cantidadEquipos;
  bool get cargando => _cargando;
  String? get error => _error;

  /// Carga todas las categorías y la cantidad de equipos de cada una
  Future<void> cargarCategorias() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _categorias = await _db.obtenerCategorias();
      for (final cat in _categorias) {
        final equipos = await _db.obtenerEquiposPorCategoria(cat.id);
        _cantidadEquipos[cat.id] = equipos.length;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Agrega una nueva categoría personalizada
  Future<bool> agregarCategoria(EquipmentCategory cat) async {
    try {
      await _db.insertarCategoria(cat);
      await cargarCategorias();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Elimina una categoría y todos sus equipos asociados
  Future<bool> eliminarCategoria(String id) async {
    try {
      await _db.eliminarCategoria(id);
      await cargarCategorias();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
