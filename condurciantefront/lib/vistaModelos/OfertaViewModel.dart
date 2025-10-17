import 'package:flutter/material.dart';
import '../modelos/ViajeModel.dart';
import '../modelos/OfertaModel.dart';
import '../servicios/api_service.dart';

class OfertaViewModel extends ChangeNotifier {
  // Campos
  ViajeModel? _viajeSeleccionado;
  TipoDeViaje? _tipoDeViajeSeleccionado;
  int _cantidadViajes = 1;
  final Set<DateTime> _diasSeleccionados = {};
  final Set<String> _diasSemanaSeleccionados = {};
  final Set<String> _diasPredeterminadosSeleccionados = {};
  final ApiService _apiService = ApiService();
  DateTime _horaInicio = DateTime.now();
  DateTime _horaFin = DateTime.now().add(Duration(hours: 4));
  double _precio = 0.0;
  String _disponibles = "0";
  List<OfertaModel> ofertas = [];
  String errorMessage = '';
  bool _isLoading = false;

  // Getters
  bool get isLoading => _isLoading;
  TipoDeViaje? get tipoDeViajeSeleccionado => _tipoDeViajeSeleccionado;
  int get cantidadViajes => _cantidadViajes;
  Set<DateTime> get diasSeleccionados => _diasSeleccionados;
  Set<String> get diasPredeterminadosSeleccionados => _diasPredeterminadosSeleccionados;
  Set<String> get diasSemanaSeleccionados => _diasSemanaSeleccionados;
  ViajeModel? get viajeSeleccionado => _viajeSeleccionado;
  DateTime get horaInicio => _horaInicio;
  DateTime get horaFin => _horaFin;
  double get precio => _precio;
  String get disponibles => _disponibles;

  // Setters
  void setViajeSeleccionado(ViajeModel viaje) {
    _viajeSeleccionado = viaje;
    notifyListeners();
  }

  void agregarDia(DateTime dia) {
    _diasSeleccionados.add(dia);
    notifyListeners();
  }

  void quitarDia(DateTime dia) {
    _diasSeleccionados.remove(dia);
    notifyListeners();
  }

  void setHoraInicio(DateTime hora) {
    _horaInicio = hora;
    notifyListeners();
  }
  void setHoraFin(DateTime hora) {
    _horaFin = hora;
    notifyListeners();
  }
  void setPrecio(double valor) {
    _precio = valor;
    notifyListeners();
  }
  void setDisponibles(String valor) {
    _disponibles = valor;
    notifyListeners();
  }
  void seleccionarTipoDeViaje(int index) {
    _tipoDeViajeSeleccionado = TipoDeViaje.values[index];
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

  void toggleDiaPredeterminado(String diaRango) {
    if (_diasPredeterminadosSeleccionados.contains(diaRango)) {
      _diasPredeterminadosSeleccionados.remove(diaRango);
    } else {
      _diasPredeterminadosSeleccionados.add(diaRango);
    }
    notifyListeners();
  }
  void confirmarDiasPredeterminados() {
    debugPrint("Días predeterminados confirmados: $_diasPredeterminadosSeleccionados");
    debugPrint("Días de la semana confirmados: $_diasSemanaSeleccionados");
  }

  // Convertir tipo de viaje del ViewModel al del modelo OfertaModel
  TipoDeViaje _convertirTipo(TipoDeViaje tipo) {
    switch (tipo) {
      case TipoDeViaje.ida:
        return TipoDeViaje.ida;
      case TipoDeViaje.vuelta:
        return TipoDeViaje.vuelta;
      case TipoDeViaje.idaYVuelta:
        return TipoDeViaje.idaYVuelta;
    }
  }

  // Generar oferta lista para enviarla a BD
  OfertaModel generarOferta() {
    if (_viajeSeleccionado == null || _tipoDeViajeSeleccionado == null) {
      throw Exception("Viaje o tipo de viaje no seleccionado");
    }
    return OfertaModel(
      viaje: _viajeSeleccionado!,
      id_oferta: null,
      dias: _diasSeleccionados.toList(),
      cantidadViajes: _cantidadViajes,
      tipoViaje: _convertirTipo(_tipoDeViajeSeleccionado!),
      diasPredeterminados: _diasPredeterminadosSeleccionados.isNotEmpty
          ? _diasPredeterminadosSeleccionados.toList()
          : ['lunes-miercoles', 'martes-jueves', 'viernes-domingo'],
      precio: _precio,
      horaInicio: _horaInicio,
      horaFin: _horaFin,
      disponibles: _disponibles,
      idViaje: 1,
      idComerciante: 1,
    );
  }
  // Crear oferta y enviar al API FUNCIONA
  Future<void> crearOferta() async {
    try {
      _isLoading = true;
      notifyListeners();

      final oferta = generarOferta();
      await _apiService.agregarOferta(oferta);

      ofertas.add(oferta);
      errorMessage = '';
    } catch (e) {
      errorMessage = 'Error al crear oferta: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  // Crear oferta usando un viaje específico
  Future<OfertaModel> crearOfertaConViaje({required ViajeModel viaje}) async {
    if (_tipoDeViajeSeleccionado == null) throw Exception("Debes seleccionar tipo de viaje");
    if (_diasSeleccionados.isEmpty) throw Exception("Debes seleccionar al menos una fecha");

    final oferta = OfertaModel(
      viaje: viaje,
      id_oferta: null,
      dias: _diasSeleccionados.toList(),
      cantidadViajes: _cantidadViajes,
      tipoViaje: _convertirTipo(_tipoDeViajeSeleccionado!),
      diasPredeterminados: _diasPredeterminadosSeleccionados.isNotEmpty
          ? _diasPredeterminadosSeleccionados.toList()
          : ['lunes-miercoles', 'martes-jueves', 'viernes-domingo'],
      precio: _precio,
      horaInicio: _horaInicio,
      horaFin: _horaFin,
      disponibles: _disponibles,
      idViaje: 1,
      idComerciante: 1,
    );
    return oferta;
            }
}