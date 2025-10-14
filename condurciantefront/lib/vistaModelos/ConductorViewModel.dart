import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../servicios/api_service.dart';
import '../modelos/OfertaModel.dart';
import '../modelos/ViajeModel.dart' hide TipoDeViaje; // ocultamos el enum duplicado

class ConductorViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  String _errorMessage = "";
  int _selectedBottomNavIndex = 0;

  Marker? _inicioMarker;
  Marker? _destinoMarker;
  final Set<Polyline> _polylines = {};
  String _direccionInicio = "";
  String _direccionDestino = "";

  final Set<int> _diasDisponibles = {};

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  int get selectedBottomNavIndex => _selectedBottomNavIndex;
  Marker? get inicioMarker => _inicioMarker;
  Marker? get destinoMarker => _destinoMarker;
  Set<Polyline> get polylines => _polylines;
  String get direccionInicio => _direccionInicio;
  String get direccionDestino => _direccionDestino;
  Set<int> get diasDisponibles => _diasDisponibles;

  void toggleDiaDisponibilidad(int diaIndex) {
    if (_diasDisponibles.contains(diaIndex)) {
      _diasDisponibles.remove(diaIndex);
    } else {
      _diasDisponibles.add(diaIndex);
    }
    notifyListeners();
  }

  Future<void> registrarDisponibilidad(BuildContext context) async {
    if (_diasDisponibles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona al menos un día disponible.")),
      );
      return;
    }

    try {
      const diasLetras = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
      final diasSeleccionados = _diasDisponibles.map((i) => diasLetras[i]).join(',');
      final nuevaOferta = OfertaModel(
        dias: DateTime.now(),
        cantidadViajes: 1,
        tipoViaje: TipoDeViaje.ida, // Usa el enum correcto, no un string
        diasPredeterminados: diasSeleccionados.split(','),
        viaje: ViajeModel( // <-- este es el parámetro requerido
          idViaje: 1,
          tipoTransporte: 'Auto',
          puntoInicio: 'Zacatecas',
          puntoDestino: 'Guadalupe',
          tipoMercancia: 'Pasajeros',
        ),
        precio: 100.0,
        horaInicio: DateTime.now(),
        horaFin: DateTime.now().add(const Duration(hours: 1)),
        disponibles: diasSeleccionados,
        idComerciante: 1,
        idViaje: 1,
      );


      final response = await _apiService.agregarOferta(nuevaOferta);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Disponibilidad registrada correctamente")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al registrar disponibilidad: $e")),
      );
    }
  }

  void onMapLongPress(LatLng posicion) async {
    if (_inicioMarker == null) {
      _isLoading = true;
      notifyListeners();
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
      _isLoading = false;
    } else if (_destinoMarker == null) {
      _isLoading = true;
      notifyListeners();
      _destinoMarker = Marker(
        markerId: const MarkerId('destino'),
        position: posicion,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      );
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
        final List<LatLng> polylineCoordinates =
        points.map((point) => LatLng(point.latitude, point.longitude)).toList();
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
}