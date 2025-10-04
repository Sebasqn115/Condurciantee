import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/rol_model.dart';
import '../vistaModelos/rol_viewmodel.dart';

class RolView extends StatelessWidget {
  const RolView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Selecciona un tipo de usuario',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  // Botón para seleccionar Comerciante
                  ElevatedButton.icon(
                    icon: const Icon(Icons.store),
                    label: const Text('Comerciante'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      // Al presionar, llamamos al ViewModel para que actualice el rol.
                      // Usamos context.read para solo llamar a la función, no para escuchar cambios.
                      context.read<RolViewModel>().seleccionarRol(RolUsuario.comerciante);
                    },
                  ),
                  const SizedBox(height: 16),
                  // Botón para seleccionar Conductor
                  ElevatedButton.icon(
                    icon: const Icon(Icons.drive_eta),
                    label: const Text('Conductor'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      context.read<RolViewModel>().seleccionarRol(RolUsuario.conductor);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}