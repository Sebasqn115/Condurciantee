import 'package:flutter/material.dart';
import '../modelos/rol_model.dart';

class RolViewModel extends ChangeNotifier {
  // El estado: guardamos el rol actual. Inicia como 'indefinido'.
  RolUsuario _rolActual = RolUsuario.indefinido;

  // Getter para que el resto de la app pueda leer el rol actual.
  RolUsuario get rolActual => _rolActual;

  // Método para cambiar el rol. La Vista llamará a esta función.
  void seleccionarRol(RolUsuario nuevoRol) {
    // Si el rol seleccionado es diferente al actual...
    if (_rolActual != nuevoRol) {
      _rolActual = nuevoRol;
      // ...notificamos a todos los widgets que están escuchando para que se actualicen.
      notifyListeners();
    }
  }
}