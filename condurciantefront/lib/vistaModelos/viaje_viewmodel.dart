// lib/vistaModelos/viaje_viewmodel.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../servicios/api_service.dart';
import '../modelos/viaje_model.dart';

class ViajeViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // --- ESTADO ---
  bool _isLoading = false;
  String _errorMessage = "";
  int _selectedBottomNavIndex = 0;

  ViajeModel? viaje;
  List<ViajeModel> viajesDisponibles = [];

  Marker? _inicioMarker;
  Marker? _destinoMarker;
  final Set<Polyline> _polylines = {};

  String _direccionInicio = "";
  String _direccionDestino = "";

  // Por defecto, el viaje será de 'ida'.
  TipoDeViaje _tipoDeViajeSeleccionado = TipoDeViaje.ida;
  int _cantidadViajes = 1; //Estado para la cantidad de viajes

  // Usamos un Set para guardar los días. Un Set es como una lista que no permite duplicados.
  // Guardaremos el índice del día (0=Lunes, 1=Martes, etc.)
  final Set<int> _diasSeleccionados = {};

  String _montoAPagar = ""; //Monto de sugerencia de pago


  // --- GETTERS ---
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  Marker? get inicioMarker => _inicioMarker;
  Marker? get destinoMarker => _destinoMarker;
  int get selectedBottomNavIndex => _selectedBottomNavIndex;
  Set<Polyline> get polylines => _polylines;
  String get direccionInicio => _direccionInicio;
  String get direccionDestino => _direccionDestino;
  TipoDeViaje get tipoDeViajeSeleccionado => _tipoDeViajeSeleccionado;
  int get cantidadViajes => _cantidadViajes;
  Set<int> get diasSeleccionados => _diasSeleccionados;
  String get montoAPagar => _montoAPagar;


  // --- MÉTODOS ---

  Future<void> obtenerViajes() async {
    _isLoading = true;
    _errorMessage = "";
    notifyListeners();
    try {
      viajesDisponibles = await _apiService.obtenerViajes();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint("Error al obtener viajes: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  void hacerViaje() { /* ... */ }
  void modificarViaje() { /* ... */ }


  void onMapLongPress(LatLng posicion) async {
    // Si no hay marcador de inicio, crea el primero Y BUSCA SU DIRECCIÓN.
    if (_inicioMarker == null) {
      _isLoading = true; // Mostramos que estamos "pensando"
      notifyListeners();

      _inicioMarker = Marker(
        markerId: const MarkerId('inicio'),
        position: posicion,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      );
      _polylines.clear();

      // ¡Llamamos a la nueva función de geocoding!
      try {
        _direccionInicio = await _apiService.obtenerDireccionDeLatLng(posicion);
      } catch(e) {
        _direccionInicio = "Error al obtener dirección";
      }

      _isLoading = false;
    }
    // Si ya hay un inicio pero no un destino, crea el segundo Y TRAZA LA RUTA.
    else if (_destinoMarker == null) {
      _isLoading = true;
      notifyListeners();

      _destinoMarker = Marker(
        markerId: const MarkerId('destino'),
        position: posicion,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      );
      await _trazarRuta(); // Esta función ya actualiza ambas direcciones

      _isLoading = false;
    }
    // Si ya existen ambos, reinicia todo.
    else {
      _inicioMarker = null;
      _destinoMarker = null;
      _polylines.clear();
      _direccionInicio = "";
      _direccionDestino = "";
    }

    notifyListeners();
  }

  Future<void> _trazarRuta() async {
    if (_inicioMarker == null || _destinoMarker == null) return;
    _polylines.clear();

    final LatLng origen = _inicioMarker!.position;
    final LatLng destino = _destinoMarker!.position;

    try {
      final directions = await _apiService.obtenerRuta(origen, destino);

      if (directions['routes'] != null && (directions['routes'] as List).isNotEmpty) {

        //Extraemos y guardamos las direcciones en nuestras nuevas variables
        _direccionInicio = directions['routes'][0]['legs'][0]['start_address'];
        _direccionDestino = directions['routes'][0]['legs'][0]['end_address'];

        final String encodedPolyline = directions['routes'][0]['overview_polyline']['points'];
        final List<PointLatLng> points = PolylinePoints().decodePolyline(encodedPolyline);
        final List<LatLng> polylineCoordinates = points
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList();
        final Polyline polyline = Polyline(
          polylineId: const PolylineId('ruta'),
          color: Colors.blueAccent,
          points: polylineCoordinates,
          width: 5,
        );
        _polylines.add(polyline);
      } else {
        _errorMessage = "No se encontró una ruta entre los puntos.";
      }
    } catch (e) {
      _errorMessage = "No se pudo trazar la ruta: $e";
      debugPrint("Error al trazar ruta: $_errorMessage");
    }
  }

  void onBottomNavTapped(int index) {
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

  // --- NUEVO MÉTODO PARA MANEJAR LA SELECCIÓN DE BÚSQUEDA ---
  Future<void> seleccionarDireccion(Map<String, dynamic> sugerencia, {required bool esInicio}) async {
    final String placeId = sugerencia['place_id'];

    try {
      final detalles = await _apiService.obtenerDetallesLugar(placeId);

      final lat = detalles['geometry']['location']['lat'];
      final lng = detalles['geometry']['location']['lng'];
      final posicion = LatLng(lat, lng);

      final String direccion = detalles['formatted_address'];

      if (esInicio) {
        _direccionInicio = direccion;
        _inicioMarker = Marker(
          markerId: const MarkerId('inicio'),
          position: posicion,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        );
      } else {
        _direccionDestino = direccion;
        _destinoMarker = Marker(
          markerId: const MarkerId('destino'),
          position: posicion,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        );
      }

      // Si ya tenemos ambos marcadores, trazamos la ruta.
      if (_inicioMarker != null && _destinoMarker != null) {
        await _trazarRuta();
      }

      notifyListeners();

    } catch (e) {
      _errorMessage = "No se pudieron obtener los detalles del lugar: $e";
      notifyListeners();
    }
  }

  // --- NUEVO MÉTODO PARA ACTUALIZAR EL TIPO DE VIAJE
  void seleccionarTipoDeViaje(int index) {
    final nuevoTipo = TipoDeViaje.values[index];
    // Si la selección no ha cambiado, no hacemos nada.
    if (_tipoDeViajeSeleccionado == nuevoTipo) return;

    _tipoDeViajeSeleccionado = nuevoTipo;

    // Si el usuario selecciona "Vuelta" y ya tenemos ambos marcadores, los intercambiamos.
    if ((_tipoDeViajeSeleccionado == TipoDeViaje.vuelta || _tipoDeViajeSeleccionado == TipoDeViaje.ida) && _inicioMarker != null && _destinoMarker != null) {
      // Intercambiamos los marcadores
      final tempMarker = _inicioMarker;
      _inicioMarker = _destinoMarker;
      _destinoMarker = tempMarker;

      // Intercambiamos las direcciones
      final tempDireccion = _direccionInicio;
      _direccionInicio = _direccionDestino;
      _direccionDestino = tempDireccion;

      // Volvemos a trazar la ruta con los puntos intercambiados
      _trazarRuta();
    }

    notifyListeners();
  }

  // Incrementar Viajes
  void incrementarViajes() {
    _cantidadViajes++;
    notifyListeners();
  }

  //Decrementar viajes
  void decrementarViajes() {
    if (_cantidadViajes > 1) {
      _cantidadViajes--;
      notifyListeners();
    }
  }

  // NUEVO MÉTODO PARA SELECCIONAR/DESELECCIONAR UN DÍA
  void toggleDiaSeleccionado(int diaIndex) {
    // Si el día ya estaba en el set, lo quitamos.
    if (_diasSeleccionados.contains(diaIndex)) {
      _diasSeleccionados.remove(diaIndex);
    }
    // Si no estaba, lo añadimos.
    else {
      _diasSeleccionados.add(diaIndex);
    }
    // Notificamos a la UI que el estado de los días ha cambiado.
    notifyListeners();
  }

  // NUEVO MÉTODO PARA EL BOTÓN DE CONFIRMACIÓN
  void confirmarDias() {
    // Por ahora, solo imprimimos los días seleccionados para confirmar que funciona.
    // En el futuro, aquí guardarías esta información para la "Oferta".
    debugPrint("Días confirmados: $_diasSeleccionados");
    // Puedes añadir lógica para mostrar un SnackBar de confirmación, etc.
  }

  // NUEVOS MÉTODOS PARA EL MONTO A PAGAR
  void actualizarMonto(String nuevoMonto) {
    _montoAPagar = nuevoMonto;
    // No llamamos a notifyListeners() aquí para no redibujar la UI con cada letra.
    // La UI se actualizará a través del controller del TextField.
  }

  void confirmarMonto() {
    // Convertimos el texto a un número decimal.
    final double? monto = double.tryParse(_montoAPagar);

    if (monto != null) {
      debugPrint("Monto confirmado por el comerciante: \$$monto");
      // TODO: Aquí guardarías el monto para la futura "Oferta".
    } else {
      debugPrint("Error: El monto ingresado no es un número válido.");
      _errorMessage = "Por favor, ingresa un monto válido.";
      notifyListeners(); // Notificamos para mostrar un posible error en la UI.
    }
  }
}