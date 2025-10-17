import 'dart:convert';
import 'package:http/http.dart' as http;
import '../modelos/OfertaModel.dart';
import '../modelos/ViajeModel.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/foundation.dart';

class ApiService {  // Sebas: 192.168.1.70  Cecy: 192.168.11.116 UNI: 10.2.83.0
  static const String baseUrlViajes = 'http://192.168.1.72:8000/api/viajes/';
  static const String baseUrlOfertas = 'http://192.168.1.72:8000/api/ofertas/';
  static const String googleApiKey = "AIzaSyBmMQJlye_EJCrqpsjneLWxSz8e4a_s9kI"; //PONER API KEY SIN RESTRICCIONES //  API CON RESTRICCIONES: AIzaSyCql6iL5F2tzbgA9ewLXYNOLzumjZnuOJk
  // AIzaSyBmMQJlye_EJCrqpsjneLWxSz8e4a_s9kI -> API SIN RESTRICCIONES
  Future<void> agregarViaje(ViajeModel viaje) async {
    final response = await http.post(
      Uri.parse(baseUrlViajes),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(viaje.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception('Error al crear viaje: ${response.body}');
    }
  }
  // Renombrado para consistencia en español
  Future<List<dynamic>> obtenerConductores() async {
    final response = await http.get(Uri.parse("$baseUrlViajes/conductores/"));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception("Error al obtener conductores: ${response.statusCode}");
    }
  }

  // Nuevo método que el ViajeViewModel necesitará, según el diagrama.
  Future<List<ViajeModel>> obtenerViajes() async {
    final url = Uri.parse(baseUrlViajes);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final String responseBody = utf8.decode(response.bodyBytes);
      final List<dynamic> body = jsonDecode(responseBody);
      return body.map((dynamic item) => ViajeModel.fromJson(item)).toList();
    } else {
      throw Exception("Error al obtener los viajes. Código de estado: ${response.statusCode}");
    }
  }

  // --- NUEVO MÉTODO PARA OBTENER LA RUTA ---
  Future<Map<String, dynamic>> obtenerRuta(LatLng origen, LatLng destino) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?origin=${origen
            .latitude},${origen.longitude}&destination=${destino
            .latitude},${destino.longitude}&key=$googleApiKey');

    // --- MEJORA DE DEPURACIÓN 1 ---
    // Imprimimos la URL exacta que vamos a llamar. Esto nos permite copiarla y
    // pegarla en un navegador para ver la respuesta de Google directamente.
    debugPrint("URL de Google Directions: $url");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      // Si todo va bien, devolvemos el JSON decodificado.
      return jsonDecode(response.body);
    } else {
      // --- MEJORA DE DEPURACIÓN 2 (LA MÁS IMPORTANTE) ---
      // Si hay un error, ahora imprimiremos el código de estado Y la respuesta completa.
      debugPrint("----------- ERROR EN GOOGLE DIRECTIONS API -----------");
      debugPrint("Código de Estado: ${response.statusCode}");
      debugPrint("Respuesta del servidor: ${response.body}");
      debugPrint("--------------------------------------------------");

      // Lanzamos una excepción con la información detallada de la respuesta.
      throw Exception("Error al obtener la ruta: ${response.body}");
    }
  }

  // --- NUEVO MÉTODO PARA BUSCAR LUGARES ---
  Future<List<dynamic>> buscarLugares(String input) async {
    // Si la búsqueda está vacía, no hacemos nada.
    if (input.isEmpty) {
      return [];
    }

    // Creamos la URL para la API de Places Autocomplete.
    // Le pasamos el texto del usuario, la clave de API y algunos parámetros
    // para acotar la búsqueda a México y específicamente a Zacatecas.
    final String url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$googleApiKey&components=country:mx&location=22.7709,-102.5734&radius=50000&strictbounds=true';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK') {
        // Devolvemos la lista de 'predictions' (sugerencias).
        return data['predictions'];
      } else {
        // La API de Google respondió pero con un error (ej. clave inválida).
        throw Exception('Error de la API de Places: ${data['error_message']}');
      }
    } else {
      // La llamada HTTP falló.
      throw Exception('Fallo al cargar las sugerencias de lugares');
    }
  }

  // --- NUEVO MÉTODO PARA GEOCODIFICACIÓN INVERSA ---
  Future<String> obtenerDireccionDeLatLng(LatLng posicion) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=${posicion.latitude},${posicion.longitude}&key=$googleApiKey');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK') {
        // La primera dirección en la lista suele ser la más precisa.
        return data['results'][0]['formatted_address'];
      } else {
        return "Dirección no encontrada";
      }
    } else {
      throw Exception("Error de Geocoding: ${response.body}");
    }
  }

  // --- NUEVO MÉTODO PARA OBTENER DETALLES DE UN LUGAR ---
  Future<Map<String, dynamic>> obtenerDetallesLugar(String placeId) async {
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=geometry,formatted_address&key=$googleApiKey');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK') {
        // Devolvemos el objeto 'result' que contiene la geometría y la dirección.
        return data['result'];
      } else {
        throw Exception('Error de la API de Place Details: ${data['error_message']}');
      }
    } else {
      throw Exception('Fallo al cargar los detalles del lugar');
    }
  }
  //-------------------------------------------------------------------------------------------------
//-------------------OFERTAS-----------------------------------------------------------------------

// --- GET: Obtener todas las ofertas ---
  Future<List<OfertaModel>> obtenerOfertas() async {
    final response = await http.get(Uri.parse(baseUrlOfertas));
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(utf8.decode(response.bodyBytes));
      return jsonList.map((json) => OfertaModel.fromJson(json as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Error al obtener ofertas: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> agregarOferta(OfertaModel oferta) async {
    final response = await http.post(
      Uri.parse(baseUrlOfertas),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(oferta.toJson()),
    );
    debugPrint('📤 Enviando oferta: ${jsonEncode(oferta.toJson())}');
    debugPrint('📥 Respuesta del backend: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Error al crear oferta: ${response.statusCode} - ${response.body}');
    }
  }

  Future<void> actualizarOferta(OfertaModel oferta) async {
    final response = await http.put(
      Uri.parse('$baseUrlOfertas${oferta.id_oferta}/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(oferta.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Error al actualizar oferta: ${response.statusCode}');
    }
  }

  Future<void> eliminarOferta(int id) async {
    final response = await http.delete(Uri.parse('$baseUrlOfertas$id/'));
    if (response.statusCode != 204) {
      throw Exception('Error al eliminar oferta: ${response.statusCode}');
    }
  }


}