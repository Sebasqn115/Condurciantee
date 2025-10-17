// lib/widgets/formulario_oferta_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/OfertaViewModel.dart';
import '../modelos/ViajeModel.dart';
import '../modelos/OfertaModel.dart'; // Importa tu enum

class FormularioOfertaWidget extends StatelessWidget {
  const FormularioOfertaWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ofertaVM = context.watch<OfertaViewModel>();
    final diasPredeterminadosOpciones = ['lunes-miercoles', 'martes-jueves', 'viernes-domingo'];

    const Color colorPrincipal = Color(0xFF04364F);
    const Color colorAcento = Color(0xFF549F93);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Realizar Oferta',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorPrincipal,
            ),
          ),
          const SizedBox(height: 20),

          // --- Tipo de Viaje ---
          const Text('Tipo de Viaje', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ToggleButtons(
            children: const [
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Ida')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Vuelta')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Ida y Vuelta')),
            ],
            isSelected: [
              ofertaVM.tipoDeViajeSeleccionado == TipoDeViaje.ida,
              ofertaVM.tipoDeViajeSeleccionado == TipoDeViaje.vuelta,
              ofertaVM.tipoDeViajeSeleccionado == TipoDeViaje.idaYVuelta,
            ],
            onPressed: (index) => ofertaVM.seleccionarTipoDeViaje(index),
            borderRadius: BorderRadius.circular(10),
            selectedColor: Colors.white,
            selectedBorderColor: colorPrincipal,
            fillColor: colorPrincipal,
            color: colorPrincipal,
          ),
          const SizedBox(height: 20),

          // --- Cantidad de Viajes ---
          const Text('Cantidad de Viajes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () {
                  context.read<OfertaViewModel>().decrementarViajes();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cantidad de viajes actualizada.'),
                      backgroundColor: colorAcento,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              Text('${ofertaVM.cantidadViajes}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () {
                  context.read<OfertaViewModel>().incrementarViajes();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cantidad de viajes actualizada.'),
                      backgroundColor: colorAcento,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // --- Elegir días de viaje (ExpansionTile) ---
          ExpansionTile(
            title: const Text(
              'Elegir días de viaje',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            initiallyExpanded: false,
            children: [
              const SizedBox(height: 10),

              // --- Seleccionar Fechas ---
              Text(
                ofertaVM.diasSeleccionados.isNotEmpty
                    ? 'Fechas seleccionadas: ${ofertaVM.diasSeleccionados.map((d) => "${d.day}/${d.month}/${d.year}").join(", ")}'
                    : 'No hay fechas seleccionadas',
                style: const TextStyle(fontSize: 16),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ofertaVM.diasPredeterminadosSeleccionados.isEmpty
                      ? colorPrincipal
                      : Colors.grey, // Deshabilitado visualmente
                  foregroundColor: Colors.white,
                ),
                onPressed: ofertaVM.diasPredeterminadosSeleccionados.isEmpty
                    ? () async {
                  final fechaSeleccionada = await showDatePicker(
                    context: context,
                    initialDate: ofertaVM.diasSeleccionados.isNotEmpty
                        ? ofertaVM.diasSeleccionados.first
                        : DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );

                  if (fechaSeleccionada != null) {
                    if (ofertaVM.diasSeleccionados.contains(fechaSeleccionada)) {
                      ofertaVM.quitarDia(fechaSeleccionada);
                    } else {
                      ofertaVM.agregarDia(fechaSeleccionada);
                    }
                  }
                }
                    : null, // deshabilitado
                child: const Text('Seleccionar Fecha'),
              ),
              const SizedBox(height: 20),

              // --- Días Predeterminados ---
              const Text('Días Predeterminados',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: diasPredeterminadosOpciones.map((dia) {
                  final seleccionado = ofertaVM.diasPredeterminadosSeleccionados.contains(dia);
                  return FilterChip(
                    label: Text(dia),
                    selected: seleccionado,
                    onSelected: ofertaVM.diasSeleccionados.isEmpty
                        ? (_) => ofertaVM.toggleDiaPredeterminado(dia)
                        : null, // deshabilitado si hay fechas seleccionadas
                    selectedColor: colorAcento,
                    backgroundColor: Colors.grey.shade200,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(color: seleccionado ? Colors.white : Colors.black),
                    shape: const StadiumBorder(),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // --- Botón Confirmar Fecha (al final del ExpansionTile) ---
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorAcento,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                onPressed: (ofertaVM.diasSeleccionados.isNotEmpty ||
                    ofertaVM.diasPredeterminadosSeleccionados.isNotEmpty)
                    ? () {
                  String mensaje = '';
                  if (ofertaVM.diasSeleccionados.isNotEmpty) {
                    mensaje +=
                    'Fechas seleccionadas: ${ofertaVM.diasSeleccionados.map((d) => "${d.day}/${d.month}/${d.year}").join(", ")}';
                  }
                  if (ofertaVM.diasPredeterminadosSeleccionados.isNotEmpty) {
                    if (mensaje.isNotEmpty) mensaje += ' | ';
                    mensaje +=
                    'Días predeterminados: ${ofertaVM.diasPredeterminadosSeleccionados.join(", ")}';
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Confirmado: $mensaje'),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
                    : null,
                child: const Text('Confirmar Fecha'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // --- Precio con botón Confirmar ---
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                      labelText: 'Precio', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => ofertaVM.setPrecio(double.tryParse(val) ?? 0.0),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorPrincipal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                ),
                onPressed: ofertaVM.precio > 0
                    ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Precio confirmado: ${ofertaVM.precio}'),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
                    : null,
                child: const Text('Confirmar Precio'),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
