// 'material.dart' es para los widgets de diseño de Material Design.
// 'provider.dart' es para la gestión de estado que conecta ViewModel y Vista.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Importamos nuestros propios archivos: la Vista y el ViewModel.
// Es buena práctica usar rutas relativas.
import 'vistas/viaje_view.dart';
import 'vistaModelos/viaje_viewmodel.dart';
import 'modelos/rol_model.dart';
import 'vistaModelos/rol_viewmodel.dart';
import 'vistas/rol_view.dart';
import 'vistas/conductor_view.dart';
import 'vistaModelos/conductor_viewmodel.dart';


// El punto de entrada principal de toda la aplicación.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider nos permite proveer varias instancias de ViewModels a la vez.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => RolViewModel()),
        ChangeNotifierProvider(create: (context) => ViajeViewModel()),
        ChangeNotifierProvider(create: (context) => ConductorViewModel()),
        // ... aquí puedes añadir más ViewModels en el futuro
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Condurciante',
        // La pantalla de inicio ahora es nuestro 'guardia de tráfico'.
        home: PantallaDecisoria(),
      ),
    );
  }
}

// Este widget actúa como un "guardia de tráfico" o "wrapper".
// Su único trabajo es escuchar al RolViewModel y decidir qué pantalla mostrar.
class PantallaDecisoria extends StatelessWidget {
  const PantallaDecisoria({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuchamos los cambios en el RolViewModel.
    final rolViewModel = context.watch<RolViewModel>();

    // Usamos un switch para decidir qué vista mostrar.
    switch (rolViewModel.rolActual) {
      case RolUsuario.comerciante:
        return const ViajeView(); // Si es comerciante, muestra la vista de viaje.
      case RolUsuario.conductor:
        return const ConductorView(); // Si es conductor, muestra su vista.
      case RolUsuario.indefinido:
      default:
      // Si no ha elegido rol, muestra la pantalla de selección.
        return const RolView();
    }
  }
}