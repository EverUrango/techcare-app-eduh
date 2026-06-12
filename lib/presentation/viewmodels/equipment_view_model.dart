import 'package:flutter/material.dart';
import '../../data/database/app_database.dart';
import '../../data/models/equipment.dart';

/// ViewModel para la pantalla de listado y formulario de equipos.
/// Gestiona la lista de equipos de una categoría y las operaciones CRUD.
class EquipmentViewModel extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;

  List<Equipment> _equipos = [];
  Map<int, String?> _ultimasFechas = {};
  bool _cargando = false;
  String? _error;

  List<Equipment> get equipos => _equipos;
  Map<int, String?> get ultimasFechas => _ultimasFechas;
  bool get cargando => _cargando;
  String? get error => _error;

  /// Carga todos los equipos de una categoría con su última fecha de mantenimiento
  Future<void> cargarEquipos(String categoriaId) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _equipos = await _db.obtenerEquiposPorCategoria(categoriaId);
      for (final eq in _equipos) {
        if (eq.id != null) {
          _ultimasFechas[eq.id!] = await _db.ultimaFechaMantenimiento(eq.id!);
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  /// Guarda o actualiza un equipo en la base de datos
  Future<bool> guardar({
    Equipment? existente,
    required String categoriaId,
    required String nombre,
    String placa = '',
    String ubicacion = '',
    String responsable = '',
    String email = '',
    String marca = '',
    String modelo = '',
    String serie = '',
    String proveedor = '',
    String direccionProveedor = '',
    String emailProveedor = '',
    String telefonoProveedor = '',
    String fechaCompra = '',
    String fechaServicio = '',
    String procesador = '',
    String velocidadProcesador = '',
    String ram = '',
    String velocidadRam = '',
    String marcaHdd = '',
    String capacidadHdd = '',
    String tecnologiaHdd = '',
    String softwareInstalado = '',
    String tipoImpresion = '',
    String conectividad = '',
    String consumibles = '',
    String resolucion = '',
    String tipoLente = '',
    String modoGrabacion = '',
    String conectividadCamara = '',
    String resolucionProyector = '',
    String lumenes = '',
    String conectividadProyector = '',
    String horasLampara = '',
  }) async {
    try {
      final eq = Equipment(
        id: existente?.id,
        categoryId: categoriaId,
        name: nombre,
        plate: placa,
        location: ubicacion,
        responsible: responsable,
        email: email,
        brand: marca,
        model: modelo,
        serial: serie,
        supplier: proveedor,
        supplierAddress: direccionProveedor,
        supplierEmail: emailProveedor,
        supplierPhone: telefonoProveedor,
        purchaseDate: fechaCompra,
        serviceDate: fechaServicio,
        processor: procesador,
        processorSpeed: velocidadProcesador,
        ram: ram,
        ramSpeed: velocidadRam,
        hddBrand: marcaHdd,
        hddCapacity: capacidadHdd,
        hddTech: tecnologiaHdd,
        softwareList: softwareInstalado,
        printType: tipoImpresion,
        connectivity: conectividad,
        consumable: consumibles,
        resolution: resolucion,
        lensType: tipoLente,
        recordingMode: modoGrabacion,
        cameraConnectivity: conectividadCamara,
        projResolution: resolucionProyector,
        lumens: lumenes,
        projConnectivity: conectividadProyector,
        lampHours: horasLampara,
      );
      if (existente == null) {
        await _db.insertarEquipo(eq);
      } else {
        await _db.actualizarEquipo(eq);
      }
      await cargarEquipos(categoriaId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Elimina un equipo y recarga la lista de la categoría
  Future<bool> eliminar(int id, String categoriaId) async {
    try {
      await _db.eliminarEquipo(id);
      await cargarEquipos(categoriaId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
