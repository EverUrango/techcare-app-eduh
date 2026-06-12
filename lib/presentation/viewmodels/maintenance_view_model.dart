import 'package:flutter/material.dart';
import '../../data/database/app_database.dart';
import '../../data/models/maintenance_log.dart';

/// ViewModel para la bitácora de mantenimientos de un equipo.
/// Gestiona los registros históricos y los contadores por tipo de mantenimiento.
class MaintenanceViewModel extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;

  List<MaintenanceLog> _registros = [];
  int _totalPreventivos = 0;
  int _totalCorrectivos = 0;
  bool _cargando = false;
  String? _error;

  List<MaintenanceLog> get registros => _registros;
  int get totalPreventivos => _totalPreventivos;
  int get totalCorrectivos => _totalCorrectivos;
  bool get cargando => _cargando;
  String? get error => _error;

  /// Carga el historial completo de mantenimientos de un equipo
  Future<void> cargarRegistros(int equipoId) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _registros = await _db.obtenerMantenimientos(equipoId);
      _totalPreventivos =
          await _db.contarMantenimientosPorTipo(equipoId, 'preventive');
      _totalCorrectivos =
          await _db.contarMantenimientosPorTipo(equipoId, 'corrective');
    } catch (e) {
      _error = e.toString();
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Agrega un nuevo registro de mantenimiento a la bitácora
  Future<bool> agregarRegistro({
    required int equipoId,
    required MaintenanceType tipo,
    required String fecha,
    String proceso = '',
    String usuarioResponsable = '',
    String responsableMantenimiento = '',
    String descripcion = '',
  }) async {
    try {
      final registro = MaintenanceLog(
        equipmentId: equipoId,
        type: tipo,
        date: fecha,
        process: proceso,
        userResponsible: usuarioResponsable,
        maintenanceResponsible: responsableMantenimiento,
        description: descripcion,
      );
      await _db.insertarMantenimiento(registro);
      await cargarRegistros(equipoId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Elimina un registro específico de la bitácora
  Future<bool> eliminarRegistro(int registroId, int equipoId) async {
    try {
      await _db.eliminarMantenimiento(registroId);
      await cargarRegistros(equipoId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
