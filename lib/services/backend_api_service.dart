import 'dart:convert';
import 'package:http/http.dart' as http;

class BackendApiService {
  static const String _baseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hlvdcqztitlogceyissk.supabase.co/rest/v1',
  );
  static const String _apiKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_VOz-mB4-7xu3WSwjK90ANA_j8QB740P',
  );

  static Map<String, String> get _headers => {
        'apikey': _apiKey,
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

    static Future<void> crearMiembro(Map<String, dynamic> miembro) async {
    final datos = Map<String, dynamic>.from(miembro)..remove('id');
    final response = await http.post(
      Uri.parse('$_baseUrl/miembros'),
      headers: _headers,
      body: json.encode(datos),
    );
    if (response.statusCode != 201) {
      throw Exception('Error al guardar miembro: ${response.body}');
    }
  }

  static Future<void> crearGrupo(Map<String, dynamic> grupo) async {
    final datos = Map<String, dynamic>.from(grupo)..remove('id');
    final response = await http.post(
      Uri.parse('$_baseUrl/grupos'),
      headers: _headers,
      body: json.encode(datos),
    );
    if (response.statusCode != 201) {
      throw Exception('Error al guardar grupo: ${response.body}');
    }
  }

      static Future<void> registrarMovimiento(Map<String, dynamic> mov) async {
    final datos = Map<String, dynamic>.from(mov)..remove('id');
    final response = await http.post(
      Uri.parse('$_baseUrl/movimientos'),
      headers: _headers,
      body: json.encode(datos),
    );
    if (response.statusCode != 201) {
      throw Exception('Error al registrar movimiento: ${response.body}');
    }
  }


  static Future<void> actualizarRegistro(
      String tabla, int id, Map<String, dynamic> datos) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl/$tabla?id=eq.$id'),
      headers: _headers,
      body: json.encode(datos),
    );
    if (response.statusCode != 200) {
      throw Exception('Error al actualizar en $tabla: ${response.body}');
    }
  }

  static Future<void> eliminarRegistro(String tabla, int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$tabla?id=eq.$id'),
      headers: _headers,
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar en $tabla: ${response.body}');
    }
  }

    static Future<List<Map<String, dynamic>>> obtenerTabla(String tabla) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$tabla?select=*&order=created_at.asc'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw Exception('Error al leer $tabla: ${response.body}');
  }
}
