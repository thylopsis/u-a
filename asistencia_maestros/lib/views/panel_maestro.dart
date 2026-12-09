import 'package:flutter/material.dart';

import '../models/bloque_clase.dart';
import '../models/maestro.dart';
import '../models/registro_asistencia.dart';
import '../utils/estado_ui.dart';
import '../utils/horario.dart';
import '../viewmodels/asistencia_viewmodel.dart';

/// Estados que el prefecto puede registrar (el pendiente no se elige).
const List<EstadoAsistencia> _estadosRegistrables = [
  EstadoAsistencia.presente,
  EstadoAsistencia.falta,
  EstadoAsistencia.retardo,
];

/// Horario del maestro y formulario para registrar su asistencia.
class PanelMaestro extends StatelessWidget {
  final AsistenciaViewModel vm;
  final Maestro maestro;

  const PanelMaestro({super.key, required this.vm, required this.maestro});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => _ContenidoPanel(
        // Si cambia la clase (nuevo bloque, otro maestro) el formulario se reinicia.
        key: ValueKey(vm.claveClase(maestro)),
        vm: vm,
        maestro: maestro,
      ),
    );
  }
}

class _ContenidoPanel extends StatefulWidget {
  final AsistenciaViewModel vm;
  final Maestro maestro;

  const _ContenidoPanel({super.key, required this.vm, required this.maestro});

  @override
  State<_ContenidoPanel> createState() => _ContenidoPanelState();
}

class _ContenidoPanelState extends State<_ContenidoPanel> {
  // null = todavía no se elige; se usa el estado que marca el reloj.
  EstadoAsistencia? _elegido;
  int _laboratorio = 0; // 0 = ninguno
  late final TextEditingController _notaCtrl;

  @override
  void initState() {
    super.initState();
    final registro = widget.vm.registroActual(widget.maestro);
    _elegido = registro?.estado;
    _laboratorio = registro?.laboratorio ?? 0;
    _notaCtrl = TextEditingController(text: registro?.nota ?? '');
  }

  @override
  void dispose() {
    _notaCtrl.dispose();
    super.dispose();
  }

  void _confirmar() {
    final vm = widget.vm;
    final estado = _elegido ?? vm.estadoActual(widget.maestro);
    if (estado == null || estado == EstadoAsistencia.pendiente) return;
    vm.confirmar(
      widget.maestro,
      estado,
      laboratorio: _laboratorio == 0 ? null : _laboratorio,
      nota: _notaCtrl.text,
    );
    setState(() => _elegido = estado);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Asistencia de ${widget.maestro.nombre} registrada')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final maestro = widget.maestro;
    final tema = Theme.of(context);
    final clase = vm.claseActual(maestro);
    final registro = vm.registroActual(maestro);
    final horario = vm.horarioDeHoy(maestro);
    final estadoMostrado = _elegido ?? vm.estadoActual(maestro);
    final estiloAvatar = estiloDe(vm.estadoActual(maestro));
    final puedeConfirmar =
        clase != null && estadoMostrado != EstadoAsistencia.pendiente;

    String etiqueta;
    Color colorEtiqueta;
    if (clase == null) {
      etiqueta = 'SIN CLASE AHORA';
      colorEtiqueta = estiloNeutro.texto;
    } else if (registro != null) {
      etiqueta = 'ASISTENCIA CONFIRMADA';
      colorEtiqueta = estiloPresente.texto;
    } else {
      etiqueta = 'SIN CONFIRMAR';
      colorEtiqueta = tema.colorScheme.primary;
    }

    return Card(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: estiloAvatar.fondo,
                      child: Icon(
                        Icons.person_outline,
                        size: 30,
                        color: estiloAvatar.texto,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Prof. ${maestro.nombre}',
                            style: tema.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            etiqueta,
                            style: tema.textTheme.labelSmall?.copyWith(
                              color: colorEtiqueta,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Horario de hoy',
                        style: tema.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      horario.length == 1 ? '1 clase' : '${horario.length} clases',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (horario.isEmpty)
                  Text('Hoy no tiene clases.', style: tema.textTheme.bodyMedium)
                else
                  for (final b in horario) _filaHorario(context, b),
                const SizedBox(height: 14),
                Text(
                  'Asistencia de la clase actual',
                  style: tema.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                if (clase == null)
                  Text(
                    'No tiene clase en este momento.',
                    style: tema.textTheme.bodyMedium,
                  )
                else ...[
                  Row(
                    children: [
                      for (final e in _estadosRegistrables)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: e == _estadosRegistrables.last ? 0 : 8,
                            ),
                            child: _BotonEstado(
                              estado: e,
                              seleccionado: estadoMostrado == e,
                              alTocar: () => setState(() => _elegido = e),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: '¿Asistió a un laboratorio?',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _laboratorio,
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem(value: 0, child: Text('Ninguno')),
                          for (var i = 1; i <= totalLaboratorios; i++)
                            DropdownMenuItem(
                              value: i,
                              child: Text('Laboratorio $i'),
                            ),
                        ],
                        onChanged: (valor) {
                          if (valor == null) return;
                          setState(() {
                            _laboratorio = valor;
                            // Si estuvo en un laboratorio, sí asistió.
                            if (valor != 0) _elegido = EstadoAsistencia.presente;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _notaCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Nota (opcional)',
                      hintText: 'Agregar una observación...',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              children: [
                Text(
                  'Se registrará solo la clase actual.',
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: puedeConfirmar ? _confirmar : null,
                    icon: const Icon(Icons.check),
                    label: Text(
                      registro == null
                          ? 'Confirmar asistencia'
                          : 'Actualizar asistencia',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filaHorario(BuildContext context, BloqueClase b) {
    final tema = Theme.of(context);
    final esActual = b.hora == widget.vm.bloqueActual;
    final estado = widget.vm.estadoDeBloque(widget.maestro, b.hora);
    final estilo = estiloDe(estado);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: esActual
            ? tema.colorScheme.primaryContainer
            : const Color(0xFF25282C),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: esActual ? tema.colorScheme.primary : const Color(0x00000000),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${rangoDeBloque(b.hora)} · Aula ${b.aula}',
              style: tema.textTheme.bodyMedium?.copyWith(
                fontWeight: esActual ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          if (esActual)
            Text(
              'AHORA',
              style: tema.textTheme.labelSmall?.copyWith(
                color: tema.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            )
          else if (estado != null)
            Icon(estilo.icono, size: 18, color: estilo.texto),
        ],
      ),
    );
  }
}

class _BotonEstado extends StatelessWidget {
  final EstadoAsistencia estado;
  final bool seleccionado;
  final VoidCallback alTocar;

  const _BotonEstado({
    required this.estado,
    required this.seleccionado,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estilo = estiloDe(estado);
    final color = seleccionado ? estilo.texto : tema.colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: seleccionado ? estilo.fondo : const Color(0x00000000),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: seleccionado ? estilo.texto : tema.colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(estilo.icono, size: 16, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                estilo.etiqueta,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
