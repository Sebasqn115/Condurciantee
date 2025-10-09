import 'package:flutter/material.dart';
import '../modelos/viaje_model.dart';
import '../modelos/oferta_model.dart' as modelo;
import '../servicios/api_service.dart';

enum TipoDeViaje { ida, vuelta, idaYvuelta }

class OfertaViewModel extends ChangeNotifier {
  // Campos
  ViajeModel? _viajeSeleccionado;
  TipoDeViaje? _tipoDeViajeSeleccionado;
  int _cantidadViajes = 1;
  DateTime? _dia; // Fecha concreta de la oferta
  final Set<String> _diasSemanaSeleccionados = {};
  final Set<String> _diasPredeterminadosSeleccionados = {};
  final ApiService _apiService = ApiService();
  DateTime _horaInicio = DateTime.now();
  DateTime _horaFin = DateTime.now().add(Duration(hours: 4));
  double _precio = 0.0;
  String _disponibles = "0";
  List<modelo.OfertaModel> ofertas = [];
  String errorMessage = '';
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Getters
  TipoDeViaje? get tipoDeViajeSeleccionado => _tipoDeViajeSeleccionado;
  int get cantidadViajes => _cantidadViajes;
  DateTime? get dia => _dia;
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
  void setDia(DateTime fecha) {
    _dia = fecha;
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
  modelo.TipoDeViaje _convertirTipo(TipoDeViaje tipo) {
    switch (tipo) {
      case TipoDeViaje.ida:
        return modelo.TipoDeViaje.ida;
      case TipoDeViaje.vuelta:
        return modelo.TipoDeViaje.vuelta;
      case TipoDeViaje.idaYvuelta:
        return modelo.TipoDeViaje.idaYvuelta;
    }
  }

  // Generar oferta lista para enviarla a BD
 modelo.OfertaModel generarOferta() {
    if (_viajeSeleccionado == null || _tipoDeViajeSeleccionado == null) {
      throw Exception("Viaje o tipo de viaje no seleccionado");
    }
    return modelo.OfertaModel(
      viaje: _viajeSeleccionado!,
      id_oferta: null,
      dias: _dia ?? DateTime.now(),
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
  Future<modelo.OfertaModel> crearOfertaConViaje({required ViajeModel viaje}) async {
    if (_tipoDeViajeSeleccionado == null) throw Exception("Debes seleccionar tipo de viaje");
    if (_dia == null) throw Exception("Debes seleccionar una fecha");

    final oferta = modelo.OfertaModel(
      viaje: viaje,
      id_oferta: null,
      dias: _dia!,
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
