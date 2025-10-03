import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2:8000/api";
  // ⚠️ IMPORTANTE:
  // - Si usas Android Emulator -> usa 10.0.2.2
  // - Si usas dispositivo físico -> usa la IP local de tu PC, ej: http://19-2.168.1.100:8000

  // Haremos que devuelva un List<Map<String, dynamic>> para ser más específicos
  Future<List<dynamic>> getConductores() async {
    final response = await http.get(Uri.parse("$baseUrl/conductores/"));

    if (response.statusCode == 200) {
      // Usamos utf8.decode para evitar problemas con acentos o caracteres especiales
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception("Error al obtener conductores: ${response.statusCode}");
    }
  }
}