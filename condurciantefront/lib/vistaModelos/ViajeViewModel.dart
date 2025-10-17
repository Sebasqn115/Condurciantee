// lib/vistaModelos/viaje_viewmodel.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../servicios/api_service.dart';
import '../modelos/ViajeModel.dart';

class ViajeViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // --- ESTADO GENERAL ---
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

  TipoDeViaje _tipoDeViajeSeleccionado = TipoDeViaje.ida;
  int _cantidadViajes = 1;
  final Set<int> _diasSeleccionados = {};
  String _montoAPagar = "";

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

  // --- MÉTODOS PRINCIPALES ---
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

  void hacerViaje() {}
  void modificarViaje() {}

  Future<void> onMapLongPress(LatLng posicion) async {
    _isLoading = true;
    notifyListeners();

    if (_inicioMarker == null) {
      _inicioMarker = Marker(
        markerId: const MarkerId('inicio'),
        position: posicion,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      );
      _polylines.clear();
      try {
        _direccionInicio = await _apiService.obtenerDireccionDeLatLng(posicion);
      } catch (e) {
        _direccionInicio = "Error al obtener dirección";
      }
    } else if (_destinoMarker == null) {
      _destinoMarker = Marker(
        markerId: const MarkerId('destino'),
        position: posicion,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      );
      await _trazarRuta();
    } else {
      _inicioMarker = null;
      _destinoMarker = null;
      _polylines.clear();
      _direccionInicio = "";
      _direccionDestino = "";
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _trazarRuta() async {
    if (_inicioMarker == null || _destinoMarker == null) return;
    _polylines.clear();

    final origen = _inicioMarker!.position;
    final destino = _destinoMarker!.position;

    try {
      final directions = await _apiService.obtenerRuta(origen, destino);

      if (directions['routes'] != null && (directions['routes'] as List).isNotEmpty) {
        _direccionInicio = directions['routes'][0]['legs'][0]['start_address'];
        _direccionDestino = directions['routes'][0]['legs'][0]['end_address'];

        final String encodedPolyline = directions['routes'][0]['overview_polyline']['points'];
        final List<PointLatLng> points = PolylinePoints().decodePolyline(encodedPolyline);
        final List<LatLng> polylineCoordinates = points.map((p) => LatLng(p.latitude, p.longitude)).toList();

        _polylines.add(Polyline(
          polylineId: const PolylineId('ruta'),
          color: Colors.blueAccent,
          points: polylineCoordinates,
          width: 5,
        ));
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

  // --- MÉTODOS DE DIRECCIÓN ---
  Future<void> seleccionarDireccion(Map<String, dynamic> sugerencia, {required bool esInicio}) async {
    final placeId = sugerencia['place_id'];

    try {
      final detalles = await _apiService.obtenerDetallesLugar(placeId);
      final lat = detalles['geometry']['location']['lat'];
      final lng = detalles['geometry']['location']['lng'];
      final posicion = LatLng(lat, lng);
      final direccion = detalles['formatted_address'];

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

      if (_inicioMarker != null && _destinoMarker != null) {
        await _trazarRuta();
      }

      notifyListeners();
    } catch (e) {
      _errorMessage = "No se pudieron obtener los detalles del lugar: $e";
      notifyListeners();
    }
  }

  void seleccionarTipoDeViaje(int index) {
    final nuevoTipo = TipoDeViaje.values[index];
    if (_tipoDeViajeSeleccionado == nuevoTipo) return;

    _tipoDeViajeSeleccionado = nuevoTipo;

    if ((_tipoDeViajeSeleccionado == TipoDeViaje.vuelta || _tipoDeViajeSeleccionado == TipoDeViaje.ida) &&
        _inicioMarker != null && _destinoMarker != null) {
      final tempMarker = _inicioMarker;
      _inicioMarker = _destinoMarker;
      _destinoMarker = tempMarker;

      final tempDireccion = _direccionInicio;
      _direccionInicio = _direccionDestino;
      _direccionDestino = tempDireccion;

      _trazarRuta();
    }

    notifyListeners();
  }

  void incrementarViajes() {
    _cantidadViajes++;
    notifyListeners();
  }

  void decrementarViajes() {
    if (_cantidadViajes > 1) {
      _cantidadViajes--;
      notifyListeners();
    }
  }

  void toggleDiaSeleccionado(int diaIndex) {
    if (_diasSeleccionados.contains(diaIndex)) {
      _diasSeleccionados.remove(diaIndex);
    } else {
      _diasSeleccionados.add(diaIndex);
    }
    notifyListeners();
  }

  void confirmarDias() {
    debugPrint("Días confirmados: $_diasSeleccionados");
  }

  void actualizarMonto(String nuevoMonto) {
    _montoAPagar = nuevoMonto;
  }

  void confirmarMonto() {
    final double? monto = double.tryParse(_montoAPagar);
    if (monto != null) {
      debugPrint("Monto confirmado: \$$monto");
    } else {
      _errorMessage = "Por favor, ingresa un monto válido.";
      notifyListeners();
    }
  }

  // --- CREAR VIAJE ---
  Future<void> crearViaje({
    required String tipoTransporte,
    required String tipoMercancia,
    required BuildContext context,
  }) async {
    if (_inicioMarker == null || _destinoMarker == null) {
      _errorMessage = "Debes seleccionar puntos de inicio y destino.";
      notifyListeners();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final nuevoViaje = ViajeModel(
        idViaje: 0,
        tipoTransporte: tipoTransporte,
        tipoMercancia: tipoMercancia,
        puntoInicio: _direccionInicio,
        puntoDestino: _direccionDestino,
      );

      await _apiService.agregarViaje(nuevoViaje);
      viajesDisponibles.add(nuevoViaje);
      _errorMessage = "";

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Viaje agregado exitosamente"),
            backgroundColor: Colors.green,
          ),
        );
      }

      debugPrint("Viaje agregado exitosamente");
    } catch (e) {
      _errorMessage = "Error al crear el viaje: $e";

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage),
            backgroundColor: Colors.red,
          ),
        );
      }

      debugPrint(_errorMessage);
    }

    _isLoading = false;
    notifyListeners();
  }
}