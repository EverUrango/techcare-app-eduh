import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category.dart';
import '../models/equipment.dart';
import '../models/maintenance_log.dart';

/// Gestor singleton de la base de datos local SQLite.
/// Usa el patrón Singleton para mantener una sola instancia activa.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final ruta = await getDatabasesPath();
    return await openDatabase(
      join(ruta, 'techcare.db'),
      version: 1,
      onCreate: _crearTablas,
    );
  }

  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        iconCodePoint INTEGER NOT NULL,
        colorValue INTEGER NOT NULL,
        isCustom INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE equipment (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        categoryId TEXT NOT NULL,
        name TEXT NOT NULL,
        plate TEXT, location TEXT, responsible TEXT, email TEXT,
        brand TEXT, model TEXT, serial TEXT,
        supplier TEXT, supplierAddress TEXT, supplierEmail TEXT, supplierPhone TEXT,
        purchaseDate TEXT, serviceDate TEXT,
        processor TEXT, processorSpeed TEXT, ram TEXT, ramSpeed TEXT,
        hddBrand TEXT, hddCapacity TEXT, hddTech TEXT, softwareList TEXT,
        printType TEXT, connectivity TEXT, consumable TEXT,
        resolution TEXT, lensType TEXT, recordingMode TEXT, cameraConnectivity TEXT,
        projResolution TEXT, lumens TEXT, projConnectivity TEXT, lampHours TEXT,
        FOREIGN KEY (categoryId) REFERENCES categories(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE maintenance_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        equipmentId INTEGER NOT NULL,
        type TEXT NOT NULL,
        date TEXT NOT NULL,
        process TEXT, userResponsible TEXT, maintenanceResponsible TEXT, description TEXT,
        FOREIGN KEY (equipmentId) REFERENCES equipment(id) ON DELETE CASCADE
      )
    ''');
    // Insertar las categorías predeterminadas al crear la base de datos
    for (final cat in EquipmentCategory.defaults) {
      await db.insert('categories', cat.toMap());
    }
  }

  // ── Categorías ─────────────────────────────────────────────────────────────
  Future<List<EquipmentCategory>> obtenerCategorias() async {
    final db = await database;
    final filas = await db.query('categories');
    return filas.map(EquipmentCategory.fromMap).toList();
  }

  Future<void> insertarCategoria(EquipmentCategory cat) async {
    final db = await database;
    await db.insert('categories', cat.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> eliminarCategoria(String id) async {
    final db = await database;
    final equipos = await db.query('equipment',
        where: 'categoryId = ?', whereArgs: [id]);
    for (final eq in equipos) {
      await db.delete('maintenance_logs',
          where: 'equipmentId = ?', whereArgs: [eq['id']]);
    }
    await db.delete('equipment', where: 'categoryId = ?', whereArgs: [id]);
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ── Equipos ────────────────────────────────────────────────────────────────
  Future<List<Equipment>> obtenerEquiposPorCategoria(String categoriaId) async {
    final db = await database;
    final filas = await db.query('equipment',
        where: 'categoryId = ?', whereArgs: [categoriaId]);
    return filas.map(Equipment.fromMap).toList();
  }

  Future<int> insertarEquipo(Equipment eq) async {
    final db = await database;
    return await db.insert('equipment', eq.toMap());
  }

  Future<void> actualizarEquipo(Equipment eq) async {
    final db = await database;
    await db.update('equipment', eq.toMap(),
        where: 'id = ?', whereArgs: [eq.id]);
  }

  Future<void> eliminarEquipo(int id) async {
    final db = await database;
    await db.delete('maintenance_logs',
        where: 'equipmentId = ?', whereArgs: [id]);
    await db.delete('equipment', where: 'id = ?', whereArgs: [id]);
  }

  // ── Mantenimientos ─────────────────────────────────────────────────────────
  Future<List<MaintenanceLog>> obtenerMantenimientos(int equipoId) async {
    final db = await database;
    final filas = await db.query('maintenance_logs',
        where: 'equipmentId = ?',
        whereArgs: [equipoId],
        orderBy: 'date DESC');
    return filas.map(MaintenanceLog.fromMap).toList();
  }

  Future<int> insertarMantenimiento(MaintenanceLog log) async {
    final db = await database;
    return await db.insert('maintenance_logs', log.toMap());
  }

  Future<void> eliminarMantenimiento(int id) async {
    final db = await database;
    await db.delete('maintenance_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<String?> ultimaFechaMantenimiento(int equipoId) async {
    final db = await database;
    final filas = await db.query('maintenance_logs',
        where: 'equipmentId = ?',
        whereArgs: [equipoId],
        orderBy: 'date DESC',
        limit: 1);
    if (filas.isEmpty) return null;
    return filas.first['date'] as String?;
  }

  Future<int> contarMantenimientosPorTipo(int equipoId, String tipo) async {
    final db = await database;
    final filas = await db.query('maintenance_logs',
        where: 'equipmentId = ? AND type = ?', whereArgs: [equipoId, tipo]);
    return filas.length;
  }
}
