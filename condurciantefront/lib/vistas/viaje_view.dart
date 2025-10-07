import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../modelos/viaje_model.dart';
import '../vistaModelos/viaje_viewmodel.dart';
import '../widgets/boton_cambiar_rol.dart';
import 'busqueda_view.dart';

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
      Provider.of<ViajeViewModel>(context, listen: false).obtenerViajes();
    });
  }

  // --- CONSTRUCCIÓN DE LA INTERFAZ DE USUARIO ---
  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ViajeViewModel>();
    final Set<Marker> markers = {
      if (viewModel.inicioMarker != null) viewModel.inicioMarker!,
      if (viewModel.destinoMarker != null) viewModel.destinoMarker!,
    };

    // Lista con los nombres de los días para el selector.
    final diasDeLaSemana = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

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
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12)))),
                    const SizedBox(height: 16),
                    const Text('Hacer Viaje', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    // --- BOTÓN PARA GUARDAR EL VIAJE EN LA BASE DE DATOS ---
                    ElevatedButton(
                      onPressed: () async {
                        final viewModel = context.read<ViajeViewModel>();
                        try {
                          await viewModel.crearViaje(
                            tipoTransporte: "Camión",
                            tipoMercancia: "Frutas",
                          );

                          if (viewModel.errorMessage.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Viaje agregado exitosamente')),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(viewModel.errorMessage)),
                            );
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error inesperado: $e')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Agregar Viaje'),
                    ),
                    const SizedBox(height: 30),

                    // --- CAMPO DE TEXTO PARA PUNTO DE INICIO ---
                    GestureDetector(
                      onTap: () async {
                        final resultado = await Navigator.push(context, MaterialPageRoute(builder: (context) => const BusquedaView()));
                        if (resultado != null && resultado is Map<String, dynamic>) {
                          context.read<ViajeViewModel>().seleccionarDireccion(resultado, esInicio: true);
                        }
                      },
                      child: AbsorbPointer(
                        child: TextField(
                          readOnly: true,
                          controller: TextEditingController(text: viewModel.direccionInicio),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.circle_outlined, color: Colors.green),
                            labelText: 'Punto Inicio',
                            hintText: 'Busca o mantén presionado el mapa',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // --- CAMPO DE TEXTO PARA PUNTO DE DESTINO ---
                    GestureDetector(
                      onTap: () async {
                        final resultado = await Navigator.push(context, MaterialPageRoute(builder: (context) => const BusquedaView()));
                        if (resultado != null && resultado is Map<String, dynamic>) {
                          context.read<ViajeViewModel>().seleccionarDireccion(resultado, esInicio: false);
                        }
                      },
                      child: AbsorbPointer(
                        child: TextField(
                          readOnly: true,
                          controller: TextEditingController(text: viewModel.direccionDestino),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                            labelText: 'Punto Destino',
                            hintText: 'Busca o mantén presionado el mapa',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- BOTONES PARA SELECCIONAR TIPO DE VIAJE ---
                    const Text('Tipo de Viaje', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ToggleButtons(
                      children: const [
                        Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Ida')),
                        Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Vuelta')),
                        Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Ida y Vuelta')),
                      ],
                      isSelected: [
                        viewModel.tipoDeViajeSeleccionado == TipoDeViaje.ida,
                        viewModel.tipoDeViajeSeleccionado == TipoDeViaje.vuelta,
                        viewModel.tipoDeViajeSeleccionado == TipoDeViaje.idaYVuelta,
                      ],
                      onPressed: (int index) {
                        context.read<ViajeViewModel>().seleccionarTipoDeViaje(index);
                      },
                      borderRadius: BorderRadius.circular(10),
                      selectedColor: Colors.white,
                      selectedBorderColor: Colors.blue[700],
                      fillColor: Colors.blue[500],
                      color: Colors.blue[500],
                    ),
                    const SizedBox(height: 20),

                    // --- WIDGET PARA SELECCIONAR CANTIDAD DE VIAJES ---
                    const Text('Cantidad de Viajes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => context.read<ViajeViewModel>().decrementarViajes(),
                        ),
                        Text(
                          '${viewModel.cantidadViajes}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => context.read<ViajeViewModel>().incrementarViajes(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --- WIDGET PARA SELECCIONAR DÍAS DE LA SEMANA ---
                    const Text('Días de Viaje', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(diasDeLaSemana.length, (index) {
                        return FilterChip(
                          label: Text(diasDeLaSemana[index]),
                          selected: viewModel.diasSeleccionados.contains(index),
                          onSelected: (bool seleccionado) {
                            context.read<ViajeViewModel>().toggleDiaSeleccionado(index);
                          },
                          backgroundColor: Colors.grey.shade200,
                          selectedColor: Colors.blue.shade700,
                          checkmarkColor: Colors.white,
                          labelStyle: TextStyle(
                            color: viewModel.diasSeleccionados.contains(index) ? Colors.white : Colors.black,
                          ),
                          shape: const CircleBorder(),
                        );
                      }),
                    ),
                    const SizedBox(height: 30),

                    // --- BOTÓN DE CONFIRMACIÓN ---
                    ElevatedButton(
                      child: const Text('Confirmar Días'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        context.read<ViajeViewModel>().confirmarDias();
                      },
                    ),
                    // 👇 --- WIDGET PARA EL MONTO A PAGAR --- 👇
                    const Text('Tarifa dispuesto a pagar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      // El teclado numérico con opción para decimales.
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      // Cada vez que el usuario escribe, llamamos al método del ViewModel.
                      onChanged: (valor) {
                        context.read<ViajeViewModel>().actualizarMonto(valor);
                      },
                      decoration: InputDecoration(
                        labelText: 'Monto por viaje',
                        hintText: 'XX.00',
                        // Un ícono de dinero para que se vea bien.
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        // Añadimos un botón de 'Confirmar' dentro del campo de texto.
                        suffixIcon: TextButton(
                          child: const Text('Confirmar'),
                          onPressed: () {
                            // Oculta el teclado al presionar confirmar.
                            FocusScope.of(context).unfocus();
                            context.read<ViajeViewModel>().confirmarMonto();
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              );
            },
          ),

          // --- CAPA 3: EL BOTÓN DE CAMBIAR ROL ---
          Positioned(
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
        selectedItemColor: Colors.blue,
        onTap: viewModel.onBottomNavTapped,
      ),
    );
  }
}