import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/asistencia_repository.dart';
import '../data/maestros_repository.dart';
import '../models/bloque_clase.dart';
import '../models/maestro.dart';
import '../models/registro_asistencia.dart';
import '../services/reloj_service.dart';
import '../utils/estado_ui.dart';
import '../utils/horario.dart';

class AsistenciaViewModel extends ChangeNotifier {
  AsistenciaViewModel(this._maestros, this._asistencias, this._reloj) {
    _maestros.addListener(notifyListeners);
    _asistencias.addListener(notifyListeners);
    _reloj.addListener(_alCambiarReloj);
    _minuto = _minutoActual();
    // Cada segundo se revisa la hora, pero solo se avisa a la pantalla
    // cuando cambia el minuto, que es lo que puede cambiar un estado.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _revisarHora());
  }

  final MaestrosRepository _maestros;
  final AsistenciaRepository _asistencias;
  final RelojService _reloj;
  Timer? _timer;
  late int _minuto;

  int _minutoActual() => _reloj.ahora.millisecondsSinceEpoch ~/ 60000;

  void _revisarHora() {
    final minuto = _minutoActual();
    if (minuto != _minuto) {
      _minuto = minuto;
      notifyListeners();
    }
  }

  void _alCambiarReloj() {
    _minuto = _minutoActual();
    notifyListeners();
  }

  DateTime get ahora => _reloj.ahora;

  // ---------- Filtro por estado (los contadores de abajo) ----------
  EstadoAsistencia? _filtro;
  EstadoAsistencia? get filtro => _filtro;

  /// Primer clic: muestra solo las aulas con ese estado. Segundo clic: todas.
  void alternarFiltro(EstadoAsistencia estado) {
    _filtro = _filtro == estado ? null : estado;
    notifyListeners();
  }

  // ---------- Aulas ----------
  /// Aulas 1 a 18, en orden ascendente.
  List<int> get aulas => List.generate(totalAulas, (i) => i + 1);

  BloqueClase? claseEnAula(int aula) {
    final bloque = bloqueActual;
    if (bloque == null) return null;
    return _maestros.claseEnAula(aula, ahora.weekday, bloque);
  }

  /// El maestro que tiene clase en esa aula en este momento.
  Maestro? maestroEnAula(int aula) {
    final clase = claseEnAula(aula);
    return clase == null ? null : _maestros.maestroPorId(clase.maestroId);
  }

  RegistroAsistencia? registroDeAula(int aula) {
    final clase = claseEnAula(aula);
    if (clase == null) return null;
    return _asistencias.obtener(clase.maestroId, ahora, clase.hora);
  }

  EstadoAsistencia? estadoDeAula(int aula) {
    final clase = claseEnAula(aula);
    final maestro = maestroEnAula(aula);
    if (clase == null || maestro == null) return null;
    return estadoDeBloque(maestro, clase.hora);
  }

  /// Aulas que se muestran: todas, o solo las del estado elegido.
  List<int> get aulasVisibles {
    if (_filtro == null) return aulas;
    return aulas.where((a) => estadoDeAula(a) == _filtro).toList();
  }

  /// Aulas con clase en este momento.
  int get totalConClase => aulas.where((a) => claseEnAula(a) != null).length;

  /// Aulas cuyo maestro ya fue marcado (presente, retardo o falta).
  int get registrados => aulas.where((a) => registroDeAula(a) != null).length;

  List<Maestro> get maestros => _maestros.maestros;

  /// Bloque en curso, o null si no hay clases en este momento.
  int? get bloqueActual => bloqueDe(ahora);

  BloqueClase? claseActual(Maestro maestro) {
    final bloque = bloqueActual;
    if (bloque == null) return null;
    return _maestros.claseEn(maestro.id, ahora.weekday, bloque);
  }

  List<BloqueClase> horarioDeHoy(Maestro maestro) =>
      _maestros.clasesDelDia(maestro.id, ahora.weekday);

  RegistroAsistencia? registroDe(Maestro maestro, int bloque) =>
      _asistencias.obtener(maestro.id, ahora, bloque);

  RegistroAsistencia? registroActual(Maestro maestro) {
    final bloque = bloqueActual;
    return bloque == null ? null : registroDe(maestro, bloque);
  }

  /// Estado de una clase de hoy: el que confirmó el prefecto o, si no lo
  /// ha confirmado, el que corresponde por el tiempo transcurrido.
  EstadoAsistencia? estadoDeBloque(Maestro maestro, int bloque) {
    final registro = registroDe(maestro, bloque);
    if (registro != null) return registro.estado;
    return estadoPorTiempo(minutosTranscurridos(ahora, bloque));
  }

  EstadoAsistencia? estadoActual(Maestro maestro) {
    final bloque = bloqueActual;
    if (bloque == null || claseActual(maestro) == null) return null;
    return estadoDeBloque(maestro, bloque);
  }

  /// Cambia cuando cambia el maestro, el día o el bloque; sirve para que el
  /// panel reinicie su formulario.
  String claveClase(Maestro maestro) =>
      '${maestro.id}-${ahora.year}-${ahora.month}-${ahora.day}-${bloqueActual ?? -1}';

  void confirmar(
    Maestro maestro,
    EstadoAsistencia estado, {
    int? laboratorio,
    String nota = '',
  }) {
    final bloque = bloqueActual;
    if (bloque == null || claseActual(maestro) == null) return;
    _asistencias.guardar(
      maestro.id,
      ahora,
      bloque,
      RegistroAsistencia(
        estado: estado,
        laboratorio: laboratorio,
        nota: nota.trim(),
      ),
    );
  }

  /// Cuántas aulas con clase tienen ese estado en este momento.
  int contar(EstadoAsistencia estado) =>
      aulas.where((a) => estadoDeAula(a) == estado).length;

  @override
  void dispose() {
    _timer?.cancel();
    _maestros.removeListener(notifyListeners);
    _asistencias.removeListener(notifyListeners);
    _reloj.removeListener(_alCambiarReloj);
    super.dispose();
  }
}
