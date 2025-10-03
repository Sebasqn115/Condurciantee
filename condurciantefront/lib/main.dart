// 'material.dart' es para los widgets de diseño de Material Design.
// 'provider.dart' es para la gestión de estado que conecta ViewModel y Vista.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Importamos nuestros propios archivos: la Vista y el ViewModel.
// Es buena práctica usar rutas relativas.
import 'vistas/pantalla_principal.dart';
import 'vistaModelos/pantalla_VistaModelo.dart';

// El punto de entrada principal de toda la aplicación.
void main() {
  runApp(const MyApp());
}

// MyApp es el widget raíz de la aplicación.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider es el widget clave de Provider.
    // Su función es crear una instancia de nuestro HomeViewModel y hacerla
    // accesible a todos los widgets que estén por debajo de él en el árbol (en este caso, toda la app).
    return ChangeNotifierProvider(
      // La propiedad 'create' construye nuestro ViewModel.
      // Esto asegura que solo haya una instancia del ViewModel para la pantalla.
      create: (context) => HomeViewModel(),

      // El hijo de nuestro Provider es la MaterialApp, la aplicación en sí.
      child: const MaterialApp(
        // Esta línea quita la molesta cinta de "DEBUG" en la esquina superior derecha.
        debugShowCheckedModeBanner: false,
        title: 'Condurciante',

        // La pantalla de inicio de nuestra aplicación ahora es HomeView.
        home: HomeView(),
      ),
    );
  }
}