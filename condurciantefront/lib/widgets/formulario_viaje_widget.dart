// lib/widgets/formulario_viaje_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vistaModelos/ViajeViewModel.dart';
import '../vistas/busqueda_view.dart';

class FormularioViajeWidget extends StatelessWidget {
  const FormularioViajeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ViajeViewModel>();
    const Color colorPrincipal = Color(0xFF04364F);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        const Text('Hacer Viaje', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorPrincipal)),
    const SizedBox(height: 20),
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
        ],
                    );
              }
}