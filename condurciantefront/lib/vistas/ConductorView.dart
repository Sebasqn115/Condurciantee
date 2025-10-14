import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/ConductorViewModel.dart';
import '../widgets/boton_cambiar_rol.dart';
import 'busqueda_view.dart';

class ConductorView extends StatefulWidget {
  const ConductorView({super.key});

  @override
  State<ConductorView> createState() => _ConductorViewState();
}

class _ConductorViewState extends State<ConductorView> {
  // Mantenemos las constantes del mapa
  static final LatLngBounds zacatecasBounds = LatLngBounds(
    southwest: const LatLng(22.7000, -102.6500),
    northeast: const LatLng(22.8500, -102.5000),
  );
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(22.774916, -102.586899),
    zoom: 13,
  );

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ConductorViewModel>();
    final Set<Marker> markers = {
      if (viewModel.inicioMarker != null) viewModel.inicioMarker!,
      if (viewModel.destinoMarker != null) viewModel.destinoMarker!,
    };
    final diasDeLaSemana = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialCameraPosition,
            cameraTargetBounds: CameraTargetBounds(zacatecasBounds),
            minMaxZoomPreference: const MinMaxZoomPreference(12, 16),
            myLocationButtonEnabled: true,
            onLongPress: viewModel.onMapLongPress, // Conectamos la función
            markers: markers,
            polylines: viewModel.polylines, // Conectamos las polilíneas
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.3,
            minChildSize: 0.15,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10.0)],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12)))),
                    const SizedBox(height: 16),
                    const Text('Panel del Conductor', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    // --- AÑADIMOS LOS CAMPOS DE TEXTO Y LA BÚSQUEDA ---
                    GestureDetector(
                      // La lógica de búsqueda se puede añadir aquí después si es necesario
                      child: AbsorbPointer(
                        child: TextField(
                          readOnly: true,
                          controller: TextEditingController(text: viewModel.direccionInicio),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.circle_outlined, color: Colors.green),
                            labelText: 'Punto Inicio',
                            hintText: 'Mantén presionado el mapa',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      child: AbsorbPointer(
                        child: TextField(
                          readOnly: true,
                          controller: TextEditingController(text: viewModel.direccionDestino),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                            labelText: 'Punto Destino',
                            hintText: 'Mantén presionado el mapa',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // --- SECCIÓN DE DÍAS DISPONIBLES (AÑADIDA DE VUELTA) ---
                    const Text('Selecciona tus días disponibles', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(diasDeLaSemana.length, (index) {
                        return FilterChip(
                          label: Text(diasDeLaSemana[index]),
                          selected: viewModel.diasDisponibles.contains(index),
                          onSelected: (bool seleccionado) {
                            context.read<ConductorViewModel>().toggleDiaDisponibilidad(index);
                          },
                          backgroundColor: Colors.grey.shade200,
                          selectedColor: Colors.orange.shade800,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: viewModel.diasDisponibles.contains(index)
                                ? Colors.white
                                : Colors.black,
                          ),
                          shape: const CircleBorder(),
                        );
                      }),
                    ),
                    const SizedBox(height: 30),

                    // --- BOTÓN DE REGISTRAR DISPONIBILIDAD (AÑADIDO DE VUELTA) ---
                    ElevatedButton(
                      child: const Text('Registrar Disponibilidad'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade800,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        viewModel.registrarDisponibilidad(context); // <-- Pasamos context aquí
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          // --- CAPA 3: EL BOTÓN DE CAMBIAR ROL (SIN CAMBIOS) ---
          const Positioned(
            top: 40.0,
            right: 16.0,
            child: BotonCambiarRol(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: 'Viaje'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Acuerdos'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Ofertas'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alertas'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
        currentIndex: viewModel.selectedBottomNavIndex,
        selectedItemColor: Colors.orange[800],
        onTap: viewModel.onBottomNavTapped,
      ),
    );
  }
}