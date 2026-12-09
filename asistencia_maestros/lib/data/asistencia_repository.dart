import 'package:flutter/foundation.dart';

import '../models/registro_asistencia.dart';

/// Asistencias confirmadas por el prefecto (en memoria, prototipo).
class AsistenciaRepository extends ChangeNotifier {
  AsistenciaRepository._();
  static final AsistenciaRepository instance = AsistenciaRepository._();

  final Map<String, RegistroAsistencia> _registros = {};

  String _clave(int maestroId, DateTime fecha, int bloque) =>
      '$maestroId-${fecha.year}-${fecha.month}-${fecha.day}-$bloque';

  RegistroAsistencia? obtener(int maestroId, DateTime fecha, int bloque) =>
      _registros[_clave(maestroId, fecha, bloque)];

  void guardar(
    int maestroId,
    DateTime fecha,
    int bloque,
    RegistroAsistencia registro,
  ) {
    _registros[_clave(maestroId, fecha, bloque)] = registro;
    notifyListeners();
  }
}
