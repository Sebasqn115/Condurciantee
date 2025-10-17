// lib/vistas/ViajeView.dart

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/ViajeViewModel.dart';
import '../vistaModelos/OfertaViewModel.dart';
import '../widgets/boton_cambiar_rol.dart';
import '../widgets/formulario_viaje_widget.dart';
import '../widgets/formulario_oferta_widget.dart';

class ViajeView extends StatefulWidget {
  const ViajeView({super.key});

  @override
  State<ViajeView> createState() => _ViajeViewState();
}

class _ViajeViewState extends State<ViajeView> {
  // --- CONSTANTES DE CONFIGURACIÓN DEL MAPA ---
  static final LatLngBounds zacatecasBounds = LatLngBounds(
    southwest: const LatLng(22.7000, -102.6500),
    northeast: const LatLng(22.8500, -102.5000),
  );
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(22.774916, -102.586899),
    zoom: 13,
  );

  // --- CICLO DE VIDA DEL WIDGET ---
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Usamos 'context.read' aquí porque solo queremos llamar a la función una vez,
      // no necesitamos que initState se reconstruya.
      context.read<ViajeViewModel>().obtenerViajes();
    });
  }

  // --- CONSTRUCCIÓN DE LA INTERFAZ DE USUARIO ---
  @override
  Widget build(BuildContext context) {
    // Obtenemos la instancia del ViajeViewModel. Usaremos 'viewModel' de forma consistente.
    // 'context.watch' asegura que la UI se reconstruya cuando haya cambios.
    final viewModel = context.watch<ViajeViewModel>();

    // Creamos el conjunto de marcadores a partir del estado del ViewModel.
    final Set<Marker> markers = {
      if (viewModel.inicioMarker != null) viewModel.inicioMarker!,
      if (viewModel.destinoMarker != null) viewModel.destinoMarker!,
    };

    const Color colorPrincipal = Color(0xFF04364F);

    return Scaffold(
        body: Stack(
          children: [
            // --- CAPA 1: EL MAPA DE GOOGLE (AL FONDO) ---
            GoogleMap(
              initialCameraPosition: _initialCameraPosition,
              cameraTargetBounds: CameraTargetBounds(zacatecasBounds),
              minMaxZoomPreference: const MinMaxZoomPreference(12, 16),
              myLocationButtonEnabled: false,
              onLongPress: viewModel.onMapLongPress,
              markers: markers,
              polylines: viewModel.polylines,
            ),

            // --- CAPA 2: LA TARJETA DESLIZABLE (ENCIMA DEL MAPA) ---
            DraggableScrollableSheet(
              initialChildSize: 0.4,
              minChildSize: 0.15,
              maxChildSize: 0.9,
              builder: (context, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10.0)],
                  ),
                  // Usamos un ListView para poner todos los componentes del formulario
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16.0),
                    children: [
                      // Handle gris para indicar que se puede deslizar.
                      Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12)))),
                      const SizedBox(height: 16),

                      // --- ENSAMBLAJE DE WIDGETS ---
                      // Cada widget de formulario es independiente y se conecta a su propio ViewModel.

                      const FormularioViajeWidget(), // Contiene los campos de Punto Inicio/Destino.

                      const SizedBox(height: 24),
                      const Divider(), // Una línea para separar visualmente las secciones.
                      const SizedBox(height: 24),

                      const FormularioOfertaWidget(), // Contiene el resto del formulario (Tipo de Viaje, Cantidad, etc.).

                      const SizedBox(height: 30),

                      // Botón final que usa la información de AMBOS ViewModels.
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          child: const Text('Publicar Viaje'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorPrincipal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () async {
                            // Usamos 'context.read' dentro de callbacks para no escuchar cambios, solo llamar funciones.
                            final viajeViewModel = context.read<ViajeViewModel>();
                            final ofertaViewModel = context.read<OfertaViewModel>();

                            // VALIDACIÓN DEL TIPO DE VIAJE
                            // 1. Verificamos si el tipo de viaje en OfertaViewModel es nulo.
                            if (ofertaViewModel.tipoDeViajeSeleccionado == null) {
                              // 2. Si es nulo, mostramos el SnackBar de advertencia.
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Falta elegir el tipo de viaje para continuar.'),
                                  backgroundColor: Colors.orange, // Un color de advertencia
                                ),
                              );
                              // 3. Detenemos la ejecución de la función.
                              return;
                            }

                            try {
                              // Lógica de guardado que tenías, ahora unificada.
                              // 1. Crea el viaje usando los datos del ViajeViewModel
                              await viajeViewModel.crearViaje(
                                context: context,
                                tipoTransporte: "Camión",
                                tipoMercancia: "Frutas",
                              );

                              // Si hubo un error al crear el viaje, nos detenemos.
                              if (viajeViewModel.errorMessage.isNotEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(viajeViewModel.errorMessage)));
                                return;
                              }

                              // 2. Tomamos el viaje recién creado para asociarlo a la oferta.
                              final viajeCreado = viajeViewModel.viajesDisponibles.last;
                              ofertaViewModel.setViajeSeleccionado(viajeCreado);

                              // 3. Creamos la oferta usando los datos del OfertaViewModel.
                              await ofertaViewModel.crearOferta();

                              // 4. Mostramos el mensaje de éxito o error final.
                              if (ofertaViewModel.errorMessage.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Viaje creado exitosamente')));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ofertaViewModel.errorMessage)));
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error inesperado: $e')));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // --- CAPA 3: EL BOTÓN DE CAMBIAR ROL ---
            const Positioned(
              top: 40.0,
              right: 16.0,
              child: BotonCambiarRol(),
            ),
          ],
        ),

        // --- BARRA DE NAVEGACIÓN INFERIOR ---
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
            backgroundColor: colorPrincipal,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white.withOpacity(0.6),
            onTap: viewModel.onBottomNavTapped,
              ),
                        );
        }
}