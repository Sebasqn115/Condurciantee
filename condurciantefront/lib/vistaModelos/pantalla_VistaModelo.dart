import 'package:flutter/material.dart';
import '../servicios/api_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class HomeViewModel extends ChangeNotifier {
  // Creamos una instancia del servicio para poder usarlo.
  final ApiService _apiService = ApiService();

  // --- ESTADO ---
  bool _isLoading = false;
  int _selectedBottomNavIndex = 0;
  List<dynamic> _conductores = []; // Lista para guardar los datos de la API
  String _errorMessage = ""; // Para guardar mensajes de error
  // --- ESTADO PARA LOS MARCADORES ---
  Marker? _inicioMarker;
  Marker? _destinoMarker;


  // --- GETTERS ---
  bool get isLoading => _isLoading;
  int get selectedBottomNavIndex => _selectedBottomNavIndex;
  List<dynamic> get conductores => _conductores;
  String get errorMessage => _errorMessage;
  Marker? get inicioMarker => _inicioMarker;
  Marker? get destinoMarker => _destinoMarker;

  // --- LÓGICA DE NEGOCIO ---

  // Ahora esta función SÍ llama a la API.
  Future<void> cargarConductores() async {
    _isLoading = true;
    _errorMessage = ""; // Limpiamos errores previos
    notifyListeners();

    try {
      _conductores = await _apiService.getConductores();
    } catch (e) {
      // Si algo sale mal, guardamos el mensaje de error.
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners(); // Notificamos que terminamos y la UI debe actualizarse
  }

  void onBottomNavTapped(int index) {
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

    // --- LÓGICA DEL MAPA ---

    // Esta función se llamará desde la Vista cuando el usuario haga una pulsación larga.
    void onMapLongPress(LatLng posicion) {
      // Si no hay marcador de inicio, crea el primero.
      if (_inicioMarker == null) {
        _inicioMarker = Marker(
          markerId: const MarkerId('inicio'),
          position: posicion,
          infoWindow: const InfoWindow(title: 'Punto de Inicio'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen), // Color verde
        );
      }
      // Si ya hay un inicio pero no un destino, crea el segundo.
      else if (_destinoMarker == null) {
        _destinoMarker = Marker(
          markerId: const MarkerId('destino'),
          position: posicion,
          infoWindow: const InfoWindow(title: 'Punto de Destino'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed), // Color rojo
        );
      }
      // Si ya existen ambos, reinicia el ciclo (borra ambos para empezar de nuevo).
      else {
        _inicioMarker = null;
        _destinoMarker = null;
      }

      // ¡Crucial! Notifica a la Vista que el estado de los marcadores ha cambiado.
      notifyListeners();
  }
}