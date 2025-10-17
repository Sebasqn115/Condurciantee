// lib/modelos/oferta_model.dart

import 'ViajeModel.dart';

class OfertaModel {
  final int? id_oferta;
  final List<DateTime> dias; // Lista de días
  final int cantidadViajes;
  final TipoDeViaje tipoViaje;
  final List<String> diasPredeterminados; // Ej: ["lunes-miercoles","martes-jueves"]
  final ViajeModel viaje; // Relación con el viaje
  final List<String> tiposTransporte; // Opcional, similar a tu agregarTipoTransporte
  final DateTime horaInicio;
  final DateTime horaFin;
  final double precio;
  final String disponibles;
  final int idComerciante;
  final int idViaje;
  OfertaModel({
    this.id_oferta,
    required this.dias,
    required this.cantidadViajes,
    required this.tipoViaje,
    required this.diasPredeterminados,
    required this.viaje,
    this.tiposTransporte = const [],
    required this.precio,
    required this.horaInicio,
    required this.horaFin,
    required this.disponibles,
    required this.idComerciante,
    required this.idViaje,
  });

  // --- Métodos del Modelo ---
  void agregarTipoTransporte(String tipo) {
    if (!tiposTransporte.contains(tipo)) {
      tiposTransporte.add(tipo);
      print("Tipo de transporte agregado: $tipo");
    }
  }

  Map<String, dynamic> toJson() {
    return {
      // 'id_oferta': id_oferta,  // No mandes si es autogenerado
      'dias': dias.map((d) => d.toIso8601String()).toList(),
      'cantidadViajes': cantidadViajes,
      'tipoViaje': tipoViaje.toString().split('.').last,
      'diasPredeterminados': diasPredeterminados.join(','),
      'id_viaje': viaje.idViaje, // este sí va
      'horaInicio': horaInicio.toIso8601String(),
      'horaFin': horaFin.toIso8601String(),
      'precio': precio,
      'disponibles': disponibles,
      'id_comerciante': idComerciante,
      'id_viaje': idViaje,
    };
  }
  factory OfertaModel.fromJson(Map<String, dynamic> json) {
    // Convertir tipoViaje de string a enum
    TipoDeViaje tipo = TipoDeViaje.values.firstWhere(
          (e) => e.toString().split('.').last == json['tipoViaje'],
      orElse: () => TipoDeViaje.ida,
    );

    // Convertir diasPredeterminados de string a lista
    List<String> diasPred = [];
    if (json['diasPredeterminados'] != null && json['diasPredeterminados'].isNotEmpty) {
      diasPred = (json['diasPredeterminados'] as String).split(',');
    }

    // Crear un viaje placeholder si no viene completo
    ViajeModel viaje = ViajeModel(
      idViaje: json['id_viaje'] ?? 0,
      tipoTransporte: '',
      puntoInicio: '',
      puntoDestino: '',
      tipoMercancia: '',
    );
    return OfertaModel(
        id_oferta: json['id_oferta'],
        dias: (json['dias'] as List).map((d) => DateTime.parse(d)).toList(),
        cantidadViajes: json['cantidadViajes'] ?? 1,
        tipoViaje: tipo,
        diasPredeterminados: diasPred,
        viaje: viaje,
        tiposTransporte: json['tiposTransporte'] != null
            ? (json['tiposTransporte'] as String).split(',')
            : [],
        precio: (json['precio'] != null) ? double.parse(json['precio'].toString()) : 0.0,
        horaInicio: json['horaInicio'] != null
            ? DateTime.parse(json['horaInicio'])
            : DateTime.now(),
        horaFin: json['horaFin'] != null
            ? DateTime.parse(json['horaFin'])
            : DateTime.now(),
        disponibles: json['disponibles'] ?? "0",
        idComerciante: json['id_comerciante'],
        idViaje: json['id_viaje'],
                        );
            }
}