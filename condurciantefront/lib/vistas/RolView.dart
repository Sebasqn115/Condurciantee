import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/RolModel.dart';
import '../vistaModelos/RolViewModel.dart';

class RolView extends StatelessWidget {
  const RolView({super.key});

  @override
  Widget build(BuildContext context) {
    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcento = Color(0xFF549F93);

    return Scaffold(
        backgroundColor: Colors.grey[200],
        body: Center(
            child:SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child:Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/CONDURCIANTE.png',
                      height: 250, // Puedes ajustar el tamaño
                    ),
                    const SizedBox(height: 16),
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 16),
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
                                foregroundColor: colorPrincipal,
                                minimumSize: const Size(double.infinity, 50),
                              ),
                              onPressed: () async {
                                // Al presionar, llamamos al ViewModel para que actualice el rol.
                                // Usamos context.read para solo llamar a la función, no para escuchar cambios.
                                final rolViewModel = context.read<RolViewModel>();
                                //context.read<RolViewModel>().seleccionarRol(RolUsuario.comerciante);
                                // Esperamos el resultado de la función.
                                final bool exito = await rolViewModel.seleccionarRol(RolUsuario.comerciante);
                                // Si NO fue exitoso y el widget todavía está en pantalla...
                                if (!exito && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(rolViewModel.errorMessage),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            // Botón para seleccionar Conductor
                            ElevatedButton.icon(
                              icon: const Icon(Icons.drive_eta),
                              label: const Text('Conductor'),
                              style: ElevatedButton.styleFrom(
                                foregroundColor: colorPrincipal,
                                minimumSize: const Size(double.infinity, 50),
                              ),
                              onPressed: () async {
                                //context.read<RolViewModel>().seleccionarRol(RolUsuario.conductor);
                                final rolViewModel = context.read<RolViewModel>();
                                final bool exito = await rolViewModel.seleccionarRol(RolUsuario.conductor);

                                if (!exito && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(rolViewModel.errorMessage),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
                ),
                      );
            }
}