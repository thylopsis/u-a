import 'package:flutter/material.dart';

import '../data/asistencia_repository.dart';
import '../data/maestros_repository.dart';
import '../models/maestro.dart';
import '../models/registro_asistencia.dart';
import '../services/reloj_service.dart';
import '../utils/estado_ui.dart';
import '../viewmodels/asistencia_viewmodel.dart';
import 'detalle_maestro_page.dart';
import 'panel_maestro.dart';
import 'reloj.dart';
import 'tarjeta_aula.dart';

/// Con esta anchura o más se muestra el panel del maestro al lado.
const double _anchoMinimoPanel = 900;

class AsistenciaPage extends StatefulWidget {
  const AsistenciaPage({super.key});

  @override
  State<AsistenciaPage> createState() => _AsistenciaPageState();
}

class _AsistenciaPageState extends State<AsistenciaPage> {
  late final AsistenciaViewModel _vm;
  int? _seleccionada; // aula resaltada (un clic)
  int? _abierta; // aula con el panel abierto (doble clic)

  @override
  void initState() {
    super.initState();
    _vm = AsistenciaViewModel(
      MaestrosRepository.instance,
      AsistenciaRepository.instance,
      RelojService.instance,
    );
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _abrirDetalle(Maestro maestro) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleMaestroPage(vm: _vm, maestro: maestro),
      ),
    );
  }

  void _alTocar(int aula, bool ancho) {
    final maestro = _vm.maestroEnAula(aula);
    if (maestro == null) return;
    if (ancho) {
      setState(() => _seleccionada = aula);
    } else {
      _abrirDetalle(maestro);
    }
  }

  void _alDobleToque(int aula, bool ancho) {
    final maestro = _vm.maestroEnAula(aula);
    if (maestro == null) return;
    if (ancho) {
      setState(() {
        _seleccionada = aula;
        _abierta = aula;
      });
    } else {
      _abrirDetalle(maestro);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width >= _anchoMinimoPanel;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _vm,
          builder: (context, _) {
            return Column(
              children: [
                _Encabezado(compacto: !ancho),
                const Divider(height: 1),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(ancho ? 24 : 12),
                    child: ancho ? _vistaAncha() : _vistaEstrecha(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _titulo({required bool ancho}) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asistencia por maestro',
          style: (ancho ? tema.textTheme.headlineMedium : tema.textTheme.titleLarge)
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Selecciona un aula para revisar el horario de su maestro y registrar asistencia.',
          style: tema.textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _vistaAncha() {
    final tema = Theme.of(context);
    final abierta = _abierta;
    final maestroAbierto = abierta == null ? null : _vm.maestroEnAula(abierta);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titulo(ancho: true),
        const SizedBox(height: 20),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _contadorMaestros(tema),
                    const SizedBox(height: 12),
                    Expanded(child: _cuadricula(true)),
                    const SizedBox(height: 12),
                    _Resumen(vm: _vm),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              SizedBox(
                width: 380,
                child: abierta == null
                    ? const _PanelVacio()
                    : maestroAbierto == null
                        ? _PanelVacio(
                            titulo: 'Aula $abierta sin clase',
                            texto: 'Esta aula ya no tiene clase en este momento.',
                          )
                        : PanelMaestro(vm: _vm, maestro: maestroAbierto),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _vistaEstrecha() {
    final tema = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titulo(ancho: false),
        const SizedBox(height: 14),
        _contadorMaestros(tema),
        const SizedBox(height: 10),
        Expanded(child: _cuadricula(false)),
        const SizedBox(height: 10),
        _Resumen(vm: _vm),
      ],
    );
  }

  /// "Maestros · marcados / total": cuántas aulas con clase ya tienen
  /// asistencia, retardo o falta confirmada.
  Widget _contadorMaestros(ThemeData tema) {
    return Text(
      'Maestros · ${_vm.registrados} / ${_vm.totalConClase}',
      style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _cuadricula(bool ancho) {
    final lista = _vm.aulasVisibles;

    if (lista.isEmpty) {
      return Center(
        child: Text(
          'No hay aulas con el estado ${estiloDe(_vm.filtro).etiqueta.toLowerCase()}.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return GridView.builder(
      itemCount: lista.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 224,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, i) {
        final aula = lista[i];
        return TarjetaAula(
          aula: aula,
          clase: _vm.claseEnAula(aula),
          maestro: _vm.maestroEnAula(aula),
          estado: _vm.estadoDeAula(aula),
          laboratorio: _vm.registroDeAula(aula)?.laboratorio,
          seleccionada: _seleccionada == aula,
          abierta: ancho && _abierta == aula,
          alTocar: () => _alTocar(aula, ancho),
          alDobleToque: () => _alDobleToque(aula, ancho),
        );
      },
    );
  }
}

class _Encabezado extends StatelessWidget {
  final bool compacto;

  const _Encabezado({required this.compacto});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compacto ? 12 : 24,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF25282C),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.apartment, color: tema.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Control de asistencia',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Universidad Politécnica',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Reloj(compacto: compacto),
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  final AsistenciaViewModel vm;

  const _Resumen({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            for (final estado in const [
              EstadoAsistencia.presente,
              EstadoAsistencia.falta,
              EstadoAsistencia.retardo,
              EstadoAsistencia.pendiente,
            ])
              Expanded(
                child: _Contador(
                  numero: vm.contar(estado),
                  etiqueta: _plural(estado),
                  estilo: estiloDe(estado),
                  activo: vm.filtro == estado,
                  alTocar: () => vm.alternarFiltro(estado),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _plural(EstadoAsistencia estado) {
    switch (estado) {
      case EstadoAsistencia.presente:
        return 'Presentes';
      case EstadoAsistencia.falta:
        return 'Faltas';
      case EstadoAsistencia.retardo:
        return 'Retardos';
      case EstadoAsistencia.pendiente:
        return 'Pendientes';
    }
  }
}

class _Contador extends StatelessWidget {
  final int numero;
  final String etiqueta;
  final EstiloEstado estilo;
  final bool activo;
  final VoidCallback alTocar;

  const _Contador({
    required this.numero,
    required this.etiqueta,
    required this.estilo,
    required this.activo,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: activo ? estilo.fondo : const Color(0x00000000),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: activo ? estilo.texto : const Color(0x00000000),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: estilo.texto,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$numero',
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Text(
              etiqueta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelVacio extends StatelessWidget {
  final String titulo;
  final String texto;

  const _PanelVacio({
    this.titulo = 'Selecciona un aula',
    this.texto =
        'Haz doble clic sobre un aula con clase para ver el horario del maestro y registrar su asistencia.',
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Card(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: estiloNeutro.fondo,
                child: Icon(
                  Icons.person_outline,
                  size: 32,
                  color: estiloNeutro.texto,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                titulo,
                style: tema.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
