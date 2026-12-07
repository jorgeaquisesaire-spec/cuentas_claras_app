import 'dart:convert';
import 'package:http/http.dart' as http;

class DivisasApiService {
  // API gratuita y abierta para tipos de cambio desde Soles (PEN)
  static const String _baseUrl = 'https://open.er-api.com/v6/latest/PEN';

  Future<Map<String, double>> obtenerTasasCambio() async {
    try {
      final response = await http
          .get(Uri.parse(_baseUrl))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;

        return {
          'USD': (rates['USD'] as num).toDouble(),
          'EUR': (rates['EUR'] as num).toDouble(),
        };
      } else {
        throw Exception('Error en el servidor: ${response.statusCode}');
      }
    } catch (e) {
      // Valores de respaldo por si el celular no tiene internet en ese momento
      return {
        'USD': 0.27,
        'EUR': 0.25,
      };
    }
  }
}
