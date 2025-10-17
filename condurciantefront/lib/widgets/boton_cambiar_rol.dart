import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/RolModel.dart';
import '../vistaModelos/RolViewModel.dart';

class BotonCambiarRol extends StatelessWidget {
  const BotonCambiarRol({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.blue.shade800,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 4,
        ),
        onPressed: () async {
          // Mostramos el diálogo de confirmación
          final confirmar = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text('Confirmación'),
                content: const Text('¿Estás seguro de cambiar de rol?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancelar'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Aceptar'),
                  ),
                ],
              );
            },
          );

          // Si el usuario confirma, ejecutamos la acción
          if (confirmar ?? false) {
            context.read<RolViewModel>().seleccionarRol(RolUsuario.indefinido);
          }
        },
        child: const Text('Cambiar Rol'),
      ),
    );
  }
}
