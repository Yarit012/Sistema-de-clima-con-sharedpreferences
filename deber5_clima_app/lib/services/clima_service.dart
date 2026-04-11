import 'dart:convert';

import 'package:http/http.dart' as http;

class ClimaService {
  static const String _apiKey = '27512e262105d38a46695d73ede19484';

  Future<Map<String, dynamic>> obtenerClima(String ciudad) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$ciudad&appid=$_apiKey&units=metric&lang=es',
    );

    final response = await http.get(url);

    if (_apiKey == 'PON_AQUI_TU_API_KEY') {
      throw Exception('Debes reemplazar la API key en clima_service.dart');
    }

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    if (response.statusCode == 404) {
      throw Exception('Ciudad no encontrada');
    }

    throw Exception('Error al consultar la API del clima');
  }
}
