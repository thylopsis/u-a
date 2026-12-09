import 'package:flutter/material.dart';

import '../models/maestro.dart';
import '../viewmodels/asistencia_viewmodel.dart';
import 'panel_maestro.dart';

/// En pantallas angostas (teléfono) el panel del maestro se abre en su propia página.
class DetalleMaestroPage extends StatelessWidget {
  final AsistenciaViewModel vm;
  final Maestro maestro;

  const DetalleMaestroPage({super.key, required this.vm, required this.maestro});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(maestro.nombre)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: PanelMaestro(vm: vm, maestro: maestro),
        ),
      ),
    );
  }
}
