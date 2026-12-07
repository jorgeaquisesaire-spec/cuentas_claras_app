import 'dart:convert';
import 'package:http/http.dart' as http;

class BackendApiService {
  // Reemplaza estos dos valores con los de tu proyecto en Supabase (Settings -> API)
    static const String _baseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hlvdcqztitlogceyissk.supabase.co/rest/v1',
  );
  static const String _apiKey = String.fromEnvironment('SUPABASE_KEY');

  static Map<String, String> get _headers => {
        'apikey': _apiKey,
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  // ==================== OPERACIONES PARA GRUPOS ====================

  // GET: Obtener todos los grupos desde el backend
  static Future<List<Map<String, dynamic>>> obtenerGrupos() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/grupos?select=*'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    } else {
      throw Exception('Error al obtener grupos: ${response.statusCode}');
    }
  }

  // POST: Enviar un nuevo grupo al backend
  static Future<void> crearGrupo(Map<String, dynamic> grupo) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/grupos'),
      headers: _headers,
      body: json.encode(grupo),
    );

    if (response.statusCode != 201) {
      throw Exception('Error al guardar grupo en backend: ${response.body}');
    }
  }

  // ==================== OPERACIONES PARA GASTOS ====================

  // GET: Obtener gastos de un grupo específico
  static Future<List<Map<String, dynamic>>> obtenerGastosPorGrupo(int grupoId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/gastos?grupo_id=eq.$grupoId&select=*'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    } else {
      throw Exception('Error al obtener gastos: ${response.statusCode}');
    }
  }

  // POST: Registrar un nuevo gasto o pago en el backend
  static Future<void> registrarGasto(Map<String, dynamic> gasto) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/gastos'),
      headers: _headers,
      body: json.encode(gasto),
    );

    if (response.statusCode != 201) {
      throw Exception('Error al registrar gasto en backend: ${response.body}');
    }
  }

  // PATCH: Actualizar un registro existente (ej. editar contacto o gasto)
  static Future<void> actualizarRegistro(
      String tabla, int id, Map<String, dynamic> datosActualizados) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/$tabla?id=eq.$id'),
      headers: _headers,
      body: json.encode(datosActualizados),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al actualizar en $tabla: ${response.body}');
    }
  }

  // DELETE: Eliminar un registro del backend
  static Future<void> eliminarRegistro(String tabla, int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$tabla?id=eq.$id'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar en $tabla: ${response.body}');
    }
  }
}
