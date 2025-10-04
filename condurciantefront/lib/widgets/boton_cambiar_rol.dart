import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/rol_model.dart';
import '../vistaModelos/rol_viewmodel.dart';

class BotonCambiarRol extends StatelessWidget {
  const BotonCambiarRol({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos Padding para darle un poco de espacio alrededor.
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton(
        // Le damos un poco de estilo para que se vea como en el mockup.
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.blue.shade800,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 4,
        ),
        // La acción que se ejecuta al presionar el botón.
        onPressed: () {
          // Llamamos a nuestro RolViewModel y le decimos que el rol ahora es 'indefinido'.
          // Nuestro 'PantallaDecisoria' en main.dart detectará este cambio y
          // nos llevará automáticamente a la pantalla de selección de rol.
          context.read<RolViewModel>().seleccionarRol(RolUsuario.indefinido);
        },
        child: const Text('Cambiar Rol'),
      ),
    );
  }
}