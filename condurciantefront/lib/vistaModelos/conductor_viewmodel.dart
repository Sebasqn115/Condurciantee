import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../servicios/api_service.dart';

// Basado en tu diagrama para ConductorViewModel
class ConductorViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();


  // --- ESTADO ---
  // Mantenemos la lógica del mapa que es compartida
  bool _isLoading = false;
  String _errorMessage = "";
  int _selectedBottomNavIndex = 0;

  Marker? _inicioMarker;
  Marker? _destinoMarker;
  final Set<Polyline> _polylines = {};
  String _direccionInicio = "";
  String _direccionDestino = "";

  // Propiedades específicas del Conductor (según tu diagrama)
  // ConductorModel? conductor;
  List<dynamic> acuerdos = [];
  final Set<int> _diasDisponibles = {};

  // --- GETTERS ---
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  int get selectedBottomNavIndex => _selectedBottomNavIndex;
  Marker? get inicioMarker => _inicioMarker;
  Marker? get destinoMarker => _destinoMarker;
  Set<Polyline> get polylines => _polylines;
  String get direccionInicio => _direccionInicio;
  String get direccionDestino => _direccionDestino;
  Set<int> get diasDisponibles => _diasDisponibles;


  // --- MÉTODOS DEL DIAGRAMA (esqueletos) ---

  void toggleDiaDisponibilidad(int diaIndex) {
    if (_diasDisponibles.contains(diaIndex)) {
      _diasDisponibles.remove(diaIndex);
    } else {
      _diasDisponibles.add(diaIndex);
    }
    notifyListeners();
  }

  void aceptarOferta() {
    // TODO: Implementar lógica para aceptar una oferta
    debugPrint("Oferta aceptada");
  }

  void registrarDisponibilidad() {
    debugPrint("Disponibilidad registrada para los días: $_diasDisponibles");
    // TODO: Implementar lógica para enviar esta información al backend.
    notifyListeners();
  }

  // MÉTODOS DE UI
  void onMapLongPress(LatLng posicion) async {
    if (_inicioMarker == null) {
      _isLoading = true;
      notifyListeners();
      _inicioMarker = Marker(markerId: const MarkerId('inicio'), position: posicion, icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen));
      _polylines.clear();
      try {
        _direccionInicio = await _apiService.obtenerDireccionDeLatLng(posicion);
      } catch(e) { _direccionInicio = "Error al obtener dirección"; }
      _isLoading = false;
    } else if (_destinoMarker == null) {
      _isLoading = true;
      notifyListeners();
      _destinoMarker = Marker(markerId: const MarkerId('destino'), position: posicion, icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed));
      await _trazarRuta();
      _isLoading = false;
    } else {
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
        _direccionInicio = directions['routes'][0]['legs'][0]['start_address'];
        _direccionDestino = directions['routes'][0]['legs'][0]['end_address'];
        final String encodedPolyline = directions['routes'][0]['overview_polyline']['points'];
        final List<PointLatLng> points = PolylinePoints().decodePolyline(encodedPolyline);
        final List<LatLng> polylineCoordinates = points.map((point) => LatLng(point.latitude, point.longitude)).toList();
        final Polyline polyline = Polyline(polylineId: const PolylineId('ruta'), color: Colors.blueAccent, points: polylineCoordinates, width: 5);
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
}