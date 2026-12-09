import 'package:flutter/foundation.dart';

import '../models/bloque_clase.dart';
import '../models/maestro.dart';
import '../utils/horario.dart';

/// Maestros y horarios en memoria (prototipo).
/// En la versión final esta información vendrá de una base de datos externa
/// y la app solo la leerá, sin poder editarla.
class MaestrosRepository extends ChangeNotifier {
  MaestrosRepository._();
  static final MaestrosRepository instance = MaestrosRepository._();

  final List<Maestro> _maestros = [];
  final List<BloqueClase> _horario = [];

  List<Maestro> get maestros => List.unmodifiable(_maestros);

  /// La clase que el maestro tiene en el bloque indicado del día indicado.
  BloqueClase? claseEn(int maestroId, int dia, int bloque) {
    for (final b in _horario) {
      if (b.maestroId == maestroId && b.dia == dia && b.hora == bloque) {
        return b;
      }
    }
    return null;
  }

  /// La clase que hay en un aula en el bloque y día indicados.
  BloqueClase? claseEnAula(int aula, int dia, int bloque) {
    for (final b in _horario) {
      if (b.aula == aula && b.dia == dia && b.hora == bloque) return b;
    }
    return null;
  }

  Maestro? maestroPorId(int id) {
    for (final m in _maestros) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Todas las clases del maestro en un día, en orden.
  List<BloqueClase> clasesDelDia(int maestroId, int dia) {
    final lista = _horario
        .where((b) => b.maestroId == maestroId && b.dia == dia)
        .toList();
    lista.sort((a, b) => a.hora.compareTo(b.hora));
    return lista;
  }

  /// Maestros y horarios inventados para las pruebas.
  void cargarEjemplos() {
    if (_maestros.isNotEmpty) return;

    const nombres = [
      'Ana Gómez',
      'Laura Ruiz',
      'Jorge Pérez',
      'Mario Ibarra',
      'Ricardo Silva',
      'Carolina Vega',
      'Pablo Nava',
      'Sofía Ortiz',
    ];

    for (var i = 0; i < nombres.length; i++) {
      final id = i + 1;
      _maestros.add(Maestro(id: id, nombre: nombres[i]));

      // Da clase en 2 de cada 3 horas. El aula rota por día y hora y nunca
      // coincide con la de otro maestro a la misma hora.
      for (var dia = DateTime.monday; dia <= DateTime.friday; dia++) {
        for (var hora = 0; hora < bloquesPorDia; hora++) {
          if ((i + dia + hora) % 3 == 0) continue;
          _horario.add(
            BloqueClase(
              maestroId: id,
              dia: dia,
              hora: hora,
              aula: (i * 2 + hora * 3 + dia) % totalAulas + 1,
            ),
          );
        }
      }
    }
    notifyListeners();
  }
}
