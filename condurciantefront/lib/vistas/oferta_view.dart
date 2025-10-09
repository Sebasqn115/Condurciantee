import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/viaje_model.dart';
import '../vistaModelos/oferta_viewmodel.dart' hide TipoDeViaje;
import '../vistaModelos/viaje_viewmodel.dart';

class OfertaView extends StatelessWidget {
  //final List<String> diasDeLaSemana = ['Lun','Mar','Mié','Jue','Vie','Sáb','Dom'];
  final List<String> diasPredeterminadosOpciones = [
    'lunes-miercoles',
    'martes-jueves',
    'viernes-domingo'
  ];
  OfertaView({super.key});
  @override
  Widget build(BuildContext context) {
    final ofertaVM = context.watch<OfertaViewModel>();
    final viajeVM = context.read<ViajeViewModel>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
            selectedBorderColor: Colors.blue[700],
            fillColor: Colors.blue[500],
            color: Colors.blue[500],
          ),
          const SizedBox(height: 20),

          const Text('Cantidad de Viajes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: ofertaVM.decrementarViajes),
              Text('${ofertaVM.cantidadViajes}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: ofertaVM.incrementarViajes),
            ],
          ),
          const SizedBox(height: 20),

          Text(
            ofertaVM.dia != null
                ? 'Fecha seleccionada: ${ofertaVM.dia!.toLocal().toString().split(' ')[0]}'
                : 'No hay fecha seleccionada',
            style: const TextStyle(fontSize: 16),
          ),
          ElevatedButton(
            onPressed: () async {
              final fechaSeleccionada = await showDatePicker(
                context: context,
                initialDate: ofertaVM.dia ?? DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (fechaSeleccionada != null) {
                ofertaVM.setDia(fechaSeleccionada);
              }
            },
            child: const Text('Seleccionar Fecha'),
          ),
          const SizedBox(height: 20),
          // --- Hora Inicio y Hora Fin ---
          Row(
            children: [
              Expanded(
                child: ListTile(
                  title: const Text('Hora Inicio'),
                  subtitle: Text('${ofertaVM.horaInicio.hour.toString().padLeft(2,'0')}:${ofertaVM.horaInicio.minute.toString().padLeft(2,'0')}'),
                  onTap: () async {
                    final hora = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(ofertaVM.horaInicio),
                    );
                    if (hora != null) {
                      ofertaVM.setHoraInicio(DateTime(
                        ofertaVM.horaInicio.year,
                        ofertaVM.horaInicio.month,
                        ofertaVM.horaInicio.day,
                        hora.hour,
                        hora.minute,
                      ));
                    }
                  },
                ),
              ),
              Expanded(
                child: ListTile(
                  title: const Text('Hora Fin'),
                  subtitle: Text('${ofertaVM.horaFin.hour.toString().padLeft(2,'0')}:${ofertaVM.horaFin.minute.toString().padLeft(2,'0')}'),
                  onTap: () async {
                    final hora = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(ofertaVM.horaFin),
                    );
                    if (hora != null) {
                      ofertaVM.setHoraFin(DateTime(
                        ofertaVM.horaFin.year,
                        ofertaVM.horaFin.month,
                        ofertaVM.horaFin.day,
                        hora.hour,
                        hora.minute,
                      ));
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // --- Precio ---
          TextField(
            decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (val) => ofertaVM.setPrecio(double.tryParse(val) ?? 0.0),
          ),
          const SizedBox(height: 20),
          // --- Disponibles ---
          TextField(
            decoration: const InputDecoration(labelText: 'Ofertas disponibles', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (val) => ofertaVM.setDisponibles(val),
          ),
          const SizedBox(height: 20),
          // --- Dias Predeterminados ---
          const Text('Días Predeterminados', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: diasPredeterminadosOpciones.map((dia) {
              final seleccionado = ofertaVM.diasPredeterminadosSeleccionados.contains(dia);
              return FilterChip(
                label: Text(dia),
                selected: seleccionado,
                onSelected: (_) => ofertaVM.toggleDiaPredeterminado(dia),
                selectedColor: Colors.blue.shade700,
                backgroundColor: Colors.grey.shade200,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(color: seleccionado ? Colors.white : Colors.black),
                shape: const StadiumBorder(),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          /* const Text('Días de la Semana', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: diasDeLaSemana.map((dia) {
              final seleccionado = ofertaVM.diasSemanaSeleccionados.contains(dia);
              return FilterChip(
                label: Text(dia),
                selected: seleccionado,
                onSelected: (_) => ofertaVM.toggleDiaSemana(dia),
                selectedColor: Colors.blue.shade700,
                backgroundColor: Colors.grey.shade200,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(color: seleccionado ? Colors.white : Colors.black),
                shape: const StadiumBorder(),
              );
            }).toList(),
          ),*/
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                try {
                  // --- Crear el viaje primero ---
                  await viajeVM.crearViaje(
                    tipoTransporte: "Camión",
                    tipoMercancia: "Frutas",
                  );
                  if (viajeVM.errorMessage.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(viajeVM.errorMessage)));
                    return;
                  }
                  // --- Tomamos el viaje recién creado ---
                  final viajeCreado = viajeVM.viajesDisponibles.last;
                  ofertaVM.setViajeSeleccionado(viajeCreado);
                  // --- Crear oferta con el viaje ---
                  await ofertaVM.crearOferta();
                  if (ofertaVM.errorMessage.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Viaje y oferta creados exitosamente')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(ofertaVM.errorMessage)),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error inesperado: $e')),
                  );
                }
              },
              child: const Text('Crear Viaje + Oferta'),
            ),
          ),
        ],
      ),
    );
  }
}
