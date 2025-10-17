import 'package:flutter/material.dart';
import '../modelos/RolModel.dart';

class RolViewModel extends ChangeNotifier {
  // El estado: guardamos el rol actual. Inicia como 'indefinido'.
  RolUsuario _rolActual = RolUsuario.indefinido;
  String _errorMessage = '';

  // Getter para que el resto de la app pueda leer el rol actual.
  RolUsuario get rolActual => _rolActual;
  String get errorMessage => _errorMessage;

  // El método ahora es asíncrono y devuelve un Future<bool> para
  // que la Vista sepa si la operación fue exitosa o no.
  Future<bool> seleccionarRol(RolUsuario nuevoRol) async {
    try {
      // --- SIMULACIÓN DE GUARDADO ---
      // Aquí, en el futuro, podrías guardar el rol en la memoria del teléfono.
      // Simulamos una pequeña espera como si fuera una operación real.
      await Future.delayed(const Duration(milliseconds: 200));

      // Si todo va bien, actualizamos el estado.
      _rolActual = nuevoRol;
      _errorMessage = '';
      notifyListeners(); // Avisamos a la Vista que el rol ha cambiado.
      return true; // Devuelve 'true' para indicar éxito.

    } catch (e) {
      // Si algo falla en el 'try', capturamos el error.
      _errorMessage = "Ocurrió un error al guardar el rol, intente nuevamente.";
      debugPrint("Error en seleccionarRol: $e");
      // No llamamos a notifyListeners aquí para que la UI no cambie de pantalla.
      return false; // Devuelve 'false' para indicar que falló.
                    }
            }
}