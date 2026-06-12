import '../database/app_database.dart';
import '../models/equipment.dart';
import '../models/maintenance_log.dart';

/// Repositorio de equipos y mantenimientos.
/// Actúa como capa intermedia entre la base de datos y los ViewModels,
/// encapsulando todas las operaciones de acceso a datos.
class EquipmentRepository {
  final AppDatabase _db = AppDatabase.instance;

  // ── Equipos ────────────────────────────────────────────────────────────────

  Future<List<Equipment>> obtenerPorCategoria(String categoriaId) =>
      _db.obtenerEquiposPorCategoria(categoriaId);

  Future<int> insertar(Equipment equipo) =>
      _db.insertarEquipo(equipo);

  Future<void> actualizar(Equipment equipo) =>
      _db.actualizarEquipo(equipo);

  Future<void> eliminar(int id) =>
      _db.eliminarEquipo(id);

  Future<String?> ultimaFecha(int equipoId) =>
      _db.ultimaFechaMantenimiento(equipoId);

  // ── Mantenimientos ─────────────────────────────────────────────────────────

  Future<List<MaintenanceLog>> obtenerMantenimientos(int equipoId) =>
      _db.obtenerMantenimientos(equipoId);

  Future<int> insertarMantenimiento(MaintenanceLog log) =>
      _db.insertarMantenimiento(log);

  Future<void> eliminarMantenimiento(int id) =>
      _db.eliminarMantenimiento(id);

  Future<int> contarPorTipo(int equipoId, String tipo) =>
      _db.contarMantenimientosPorTipo(equipoId, tipo);
}
