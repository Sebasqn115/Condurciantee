// lib/modelos/viaje_model.dart

// Representa la estructura de un Viaje, tal como se define en el diagrama.
// Es la 'M' (Modelo) en MVVM.
enum TipoDeViaje { ida, vuelta, idaYVuelta }
class ViajeModel {
  final int idViaje;
  final String tipoTransporte;
  final String puntoInicio;
  final String puntoDestino;
  final String tipoMercancia;

  ViajeModel({
    required this.idViaje,
    required this.tipoTransporte,
    required this.puntoInicio,
    required this.puntoDestino,
    required this.tipoMercancia,
  });

  factory ViajeModel.fromJson(Map<String, dynamic> json) {
    return ViajeModel(
      idViaje: json['id_viaje'],
      tipoTransporte: json['tipoTransporte'],
      puntoInicio: json['puntoInicio'],
      puntoDestino: json['puntoDestino'],
      tipoMercancia: json['tipoMercancia'],
    );
  }

  // --- Métodos del Modelo (según el diagrama) ---
  // Por ahora son solo esqueletos, la lógica se añadirá después.

  void agregarPuntoInicio(String punto) {
    // TODO: Implementar la lógica para agregar el punto de inicio.
    print("Punto de inicio agregado: $punto");
  }

  void agregarPuntoDestino(String punto) {
    // TODO: Implementar la lógica para agregar el punto de destino.
    print("Punto de destino agregado: $punto");
  }

  void agregarTipoMercancia(String tipo) {
    // TODO: Implementar la lógica para agregar el tipo de mercancía.
    print("Tipo de mercancía agregado: $tipo");
  }

  void agregarTipoTransporte(String tipo) {
    // TODO: Implementar la lógica para agregar el tipo de transporte.
    print("Tipo de transporte agregado: $tipo");
  }

  Map<String, dynamic> toJson() {
    return {
      'id_viaje': idViaje,
      'tipoTransporte': tipoTransporte,
      'puntoInicio': puntoInicio,
      'puntoDestino': puntoDestino,
      'tipoMercancia': tipoMercancia,
                    };
            }
}