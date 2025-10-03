// --- IMPORTACIONES ---
// Importamos los paquetes necesarios para que este archivo funcione.
import 'package:flutter/material.dart'; // El paquete principal de Flutter para la UI.
import 'package:google_maps_flutter/google_maps_flutter.dart'; // El paquete para mostrar el mapa.
import 'package:provider/provider.dart'; // El paquete para la gestión de estado (conectar con el ViewModel).
import '../vistaModelos/pantalla_VistaModelo.dart'; // Importamos nuestro propio ViewModel.

// --- DEFINICIÓN DEL WIDGET ---
// Convertimos HomeView a un StatefulWidget. Esto es necesario porque necesitamos
// usar el método `initState`, que solo existe en los States. `initState` nos permite
// ejecutar una acción (como cargar datos) una única vez cuando el widget se crea.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  // --- CONSTANTES DE CONFIGURACIÓN DEL MAPA ---
  // Definimos las configuraciones del mapa como constantes estáticas para mantener
  // el código del widget `build` más limpio y legible.

  // `zacatecasBounds` crea un "corral" geográfico. El usuario no podrá mover
  // la cámara del mapa fuera de estos límites, manteniendo el foco en la ciudad.
  static final LatLngBounds zacatecasBounds = LatLngBounds(
    southwest: const LatLng(22.7000, -102.6500), // Esquina inferior izquierda del mapa.
    northeast: const LatLng(22.8500, -102.5000), // Esquina superior derecha del mapa.
  );

  // `_initialCameraPosition` define la vista inicial del mapa cuando la app carga.
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(22.774916, -102.586899), // El punto exacto en el centro (Zacatecas, Zacatecas).
    zoom: 13, // El nivel de zoom inicial. Un número más alto acerca más la vista.
  );

  // --- CICLO DE VIDA DEL WIDGET ---
  @override
  void initState() {
    super.initState();
    // `initState` se ejecuta una sola vez cuando este widget se inserta en el árbol.
    // Es el lugar perfecto para iniciar la carga de datos.

    // `WidgetsBinding.instance.addPostFrameCallback` es un truco seguro para ejecutar
    // código justo después de que el primer frame del widget se haya pintado.
    // Esto evita errores al intentar acceder al 'context' antes de que esté listo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Usamos Provider para encontrar nuestro HomeViewModel y llamamos a su función
      // para que empiece a cargar los datos de la API en segundo plano.
      // `listen: false` es una optimización importante aquí, le dice al widget que
      // no necesita redibujarse por los cambios que ocurran DENTRO de esta función.
      Provider.of<HomeViewModel>(context, listen: false).cargarConductores();
    });
  }

  // --- CONSTRUCCIÓN DE LA INTERFAZ DE USUARIO ---
  @override
  Widget build(BuildContext context) {
    // Obtenemos la instancia de nuestro ViewModel.
    // Usamos `context.watch<T>()`, que es una forma corta y moderna de Provider
    // para decirle a este widget: "Observa el HomeViewModel. Si él cambia
    // (es decir, si llama a notifyListeners), por favor reconstrúyete para mostrar los nuevos datos".
    final viewModel = context.watch<HomeViewModel>();

    // Creamos un Set de marcadores a partir de los que están en el ViewModel.
    // El .whereType<Marker>() es un truco para filtrar los nulos si aún no existen.
    final Set<Marker> markers = {
      if (viewModel.inicioMarker != null) viewModel.inicioMarker!,
      if (viewModel.destinoMarker != null) viewModel.destinoMarker!,
    };

    // `Scaffold` es el esqueleto básico de una pantalla de Material Design.
    // Nos da acceso a un AppBar, Body, BottomNavigationBar, etc.
    return Scaffold(
      // `body` es el contenido principal de la pantalla.
      // Usamos un `Stack` para poder poner widgets uno encima de otro, como capas.
      body: Stack(
        children: [
          // --- CAPA 1: EL MAPA DE GOOGLE (AL FONDO) ---
          GoogleMap(
            initialCameraPosition: _initialCameraPosition,
            cameraTargetBounds: CameraTargetBounds(zacatecasBounds),
            minMaxZoomPreference: const MinMaxZoomPreference(12, 16),
            myLocationButtonEnabled: false, // Desactivamos el botón de "mi ubicación" por ahora.
            // Conectamos la función de pulsación larga del mapa al ViewModel.
            onLongPress: viewModel.onMapLongPress,
            // Le pasamos el conjunto de marcadores que debe dibujar.
            markers: markers
          ),

          // --- CAPA 2: LA TARJETA DESLIZABLE (ENCIMA DEL MAPA) ---
          // `DraggableScrollableSheet` es el widget perfecto para crear una interfaz
          // como la de Uber o Google Maps, donde una tarjeta se puede deslizar.
          DraggableScrollableSheet(
            initialChildSize: 0.4, // La tarjeta empieza ocupando el 40% de la pantalla.
            minChildSize: 0.15,    // Lo más pequeña que se puede hacer.
            maxChildSize: 0.9,     // Lo más grande que se puede hacer.
            builder: (context, scrollController) {
              // `builder` construye el contenido de la tarjeta deslizable.
              return Container(
                // La decoración de la tarjeta: color, bordes redondeados y sombra.
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10.0)],
                ),
                // `ListView` permite que el contenido dentro de la tarjeta sea desplazable
                // si es más alto que el espacio disponible.
                child: ListView(
                  controller: scrollController, // Es crucial pasarle este controlador.
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // Handle gris para dar una pista visual de que se puede deslizar.
                    Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12)))),
                    const SizedBox(height: 16),
                    // Contenido del formulario del mockup.
                    const Text('Hacer Viaje', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    // --- CAMPOS DE TEXTO CONECTADOS (DE SOLO LECTURA POR AHORA) ---
                    // Mostraremos las coordenadas en los campos para ver la conexión.
                    TextField(
                      readOnly: true, // Hacemos que no se pueda escribir
                      controller: TextEditingController(
                        text: viewModel.inicioMarker?.position.toString() ?? 'Selecciona un punto de inicio',
                      ),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.circle_outlined, color: Colors.green),
                        labelText: 'Punto Inicio',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      readOnly: true,
                      controller: TextEditingController(
                        text: viewModel.destinoMarker?.position.toString() ?? 'Selecciona un punto de destino',
                      ),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                        labelText: 'Punto Destino',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    // Aquí puedes seguir añadiendo el resto de tu formulario (Cantidad, Tarifa, etc.)
                  ],
                ),
              );
            },
          ),
        ],
      ),

      // --- BARRA DE NAVEGACIÓN INFERIOR ---
      // `bottomNavigationBar` coloca una barra en la parte inferior de la pantalla.
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Esto asegura que todos los ítems se muestren.
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'Viaje'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Acuerdos'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Ofertas'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alertas'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
        // El `currentIndex` (ítem seleccionado) se obtiene directamente del estado del ViewModel.
        currentIndex: viewModel.selectedBottomNavIndex,
        selectedItemColor: Colors.blue[800], // Color para el ítem activo.
        // `onTap` se activa cuando el usuario toca un ítem. Llama a la función
        // correspondiente en el ViewModel para actualizar el estado.
        onTap: viewModel.onBottomNavTapped,
      ),
    );
  }
}