import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/miembro.dart';
import '../models/movimiento_base.dart';
import 'backend_api_service.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  List<Map<String, dynamic>> _webMiembros = [];
  List<Map<String, dynamic>> _webMovimientos = [];
  int _webAutoId = 4;
  bool _webInicializado = false;

  DatabaseHelper._init();

  Future<void> _asegurarDatosWeb() async {
    if (_webInicializado) return;
    final prefs = await SharedPreferences.getInstance();
    final miembrosJson = prefs.getString('web_miembros_v2');
    final movimientosJson = prefs.getString('web_movimientos_v2');
    _webAutoId = prefs.getInt('web_auto_id_v2') ?? 6;

    if (miembrosJson != null) {
      _webMiembros = List<Map<String, dynamic>>.from(jsonDecode(miembrosJson));
      _webMovimientos = movimientosJson != null
          ? List<Map<String, dynamic>>.from(jsonDecode(movimientosJson))
          : [];
    } else {
      _webMiembros = [
        {'id': 1, 'nombre': 'Carlos Ramírez', 'grupo': 'Viaje a Mejía'},
        {'id': 2, 'nombre': 'Sofía Torres', 'grupo': 'Alquiler de Departamento'},
        {'id': 3, 'nombre': 'Juan Quispe', 'grupo': 'Almuerzo Grupal'},
        {'id': 4, 'nombre': 'Lucía Apaza', 'grupo': 'Pago de Luz'},
        {'id': 5, 'nombre': 'Francisco Apaza', 'grupo': 'Alquiler de Departamento'},
      ];
      _webMovimientos = [];
      _webAutoId = 6;
      await _guardarWeb();
    }
    _webInicializado = true;
  }

  Future<void> _guardarWeb() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('web_miembros_v2', jsonEncode(_webMiembros));
    await prefs.setString('web_movimientos_v2', jsonEncode(_webMovimientos));
    await prefs.setInt('web_auto_id_v2', _webAutoId);
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cuentas_claras.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE miembros (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        grupo TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE movimientos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        miembroId INTEGER NOT NULL,
        tipo TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        monto REAL NOT NULL,
        fecha TEXT NOT NULL,
        cantidadPersonas INTEGER DEFAULT 1,
        FOREIGN KEY (miembroId) REFERENCES miembros (id) ON DELETE CASCADE
      )
    ''');

    await db.insert('miembros', {'nombre': 'Carlos Ramírez', 'grupo': 'Viaje a Mejía'});
    await db.insert('miembros', {'nombre': 'Sofía Torres', 'grupo': 'Alquiler de Departamento'});
    await db.insert('miembros', {'nombre': 'Juan Quispe', 'grupo': 'Almuerzo Grupal'});
    await db.insert('miembros', {'nombre': 'Lucía Apaza', 'grupo': 'Pago de Luz'});
    await db.insert('miembros', {'nombre': 'Francisco Apaza', 'grupo': 'Alquiler de Departamento'});
  }

    Future<int> insertarMiembro(Miembro miembro) async {
    int id;
    if (kIsWeb) {
      await _asegurarDatosWeb();
      id = _webAutoId++;
      _webMiembros.add({'id': id, 'nombre': miembro.nombre, 'grupo': miembro.grupo});
      await _guardarWeb();
    } else {
      final db = await instance.database;
      id = await db.insert('miembros', miembro.toMap());
    }
    try {
      await BackendApiService.crearMiembro({
        'id': id,
        'nombre': miembro.nombre,
        'grupo': miembro.grupo,
      });
      await BackendApiService.crearGrupo({
        'nombre': miembro.nombre,
        'grupo': miembro.grupo,
      });
    } catch (e) {
      print('Error Supabase: $e');
    }
    return id;
  }


    Future<List<Miembro>> obtenerMiembrosConBalance() async {
    try {
      final miembrosRemotos = await BackendApiService.obtenerTabla('miembros');
      final movsRemotos = await BackendApiService.obtenerTabla('movimientos');

      return miembrosRemotos.reversed.map((m) {
        final movs = movsRemotos.where((mov) => mov['miembroId'] == m['id']);
        double prestado = 0;
        double pagado = 0;
        for (var mov in movs) {
          if (mov['tipo'] == 'PRESTAMO') {
            prestado += (mov['monto'] as num).toDouble();
          }
          if (mov['tipo'] == 'PAGO') {
            pagado += (mov['monto'] as num).toDouble();
          }
        }
        return Miembro(
          id: m['id'],
          nombre: m['nombre'],
          grupo: m['grupo'],
          totalPrestado: prestado,
          totalPagado: pagado,
        );
      }).toList();
    } catch (e) {
      print('Usando respaldo local por error de red: $e');
    }

    if (kIsWeb) {
      await _asegurarDatosWeb();
      return _webMiembros.reversed.map((m) {
        final movs = _webMovimientos.where((mov) => mov['miembroId'] == m['id']);
        double prestado = 0;
        double pagado = 0;
        for (var mov in movs) {
          if (mov['tipo'] == 'PRESTAMO') {
            prestado += (mov['monto'] as num).toDouble();
          }
          if (mov['tipo'] == 'PAGO') {
            pagado += (mov['monto'] as num).toDouble();
          }
        }
        return Miembro(
          id: m['id'],
          nombre: m['nombre'],
          grupo: m['grupo'],
          totalPrestado: prestado,
          totalPagado: pagado,
        );
      }).toList();
    }

    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT 
        m.id, 
        m.nombre, 
        m.grupo,
        COALESCE(SUM(CASE WHEN mov.tipo = 'PRESTAMO' THEN mov.monto ELSE 0 END), 0) AS totalPrestado,
        COALESCE(SUM(CASE WHEN mov.tipo = 'PAGO' THEN mov.monto ELSE 0 END), 0) AS totalPagado
      FROM miembros m
      LEFT JOIN movimientos mov ON m.id = mov.miembroId
      GROUP BY m.id
      ORDER BY m.id DESC
    ''');

    return result.map((json) => Miembro.fromMap(json)).toList();
  }

    Future<int> insertarMovimiento(MovimientoBase movimiento) async {
    final map = movimiento.toMap();
    if (kIsWeb) {
      await _asegurarDatosWeb();
      final id = _webAutoId++;
      map['id'] = id;
      _webMovimientos.add(map);
      await _guardarWeb();
      try {
        await BackendApiService.registrarMovimiento(map);
      } catch (_) {}
      return id;
    }
    final db = await instance.database;
    final id = await db.insert('movimientos', map);
    map['id'] = id;
    try {
      await BackendApiService.registrarMovimiento(map);
    } catch (_) {}
    return id;
  }

    Future<List<Map<String, dynamic>>> obtenerMovimientosPorMiembro(
      int miembroId, String tipoFiltro) async {
    try {
      final movsRemotos = await BackendApiService.obtenerTabla('movimientos');
      return movsRemotos
          .where((m) => m['miembroId'] == miembroId && m['tipo'] == tipoFiltro)
          .toList()
          .reversed
          .toList();
    } catch (_) {}

    if (kIsWeb) {
      await _asegurarDatosWeb();
      return _webMovimientos
          .where((m) => m['miembroId'] == miembroId && m['tipo'] == tipoFiltro)
          .toList()
          .reversed
          .toList();
    }
    final db = await instance.database;
    return await db.query(
      'movimientos',
      where: 'miembroId = ? AND tipo = ?',
      whereArgs: [miembroId, tipoFiltro],
      orderBy: 'id DESC',
    );
  }

  Future<int> eliminarMovimiento(int id) async {
    try {
      await BackendApiService.eliminarRegistro('movimientos', id);
    } catch (_) {}
    if (kIsWeb) {
      await _asegurarDatosWeb();
      _webMovimientos.removeWhere((m) => m['id'] == id);
      await _guardarWeb();
      return 1;
    }
    final db = await instance.database;
    return await db.delete('movimientos', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> actualizarMiembro(int id, String nombre, String grupo) async {
    try {
      await BackendApiService.actualizarRegistro('miembros', id, {'nombre': nombre, 'grupo': grupo});
    } catch (_) {}
    if (kIsWeb) {
      await _asegurarDatosWeb();
      final index = _webMiembros.indexWhere((m) => m['id'] == id);
      if (index != -1) {
        _webMiembros[index]['nombre'] = nombre;
        _webMiembros[index]['grupo'] = grupo;
        await _guardarWeb();
      }
      return 1;
    }
    final db = await instance.database;
    return await db.update('miembros', {'nombre': nombre, 'grupo': grupo}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> eliminarMiembro(int id) async {
    try {
      await BackendApiService.eliminarRegistro('miembros', id);
    } catch (_) {}
    if (kIsWeb) {
      await _asegurarDatosWeb();
      _webMovimientos.removeWhere((m) => m['miembroId'] == id);
      _webMiembros.removeWhere((m) => m['id'] == id);
      await _guardarWeb();
      return 1;
    }
    final db = await instance.database;
    await db.delete('movimientos', where: 'miembroId = ?', whereArgs: [id]);
    return await db.delete('miembros', where: 'id = ?', whereArgs: [id]);
  }
}
