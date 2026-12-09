/// Una clase del horario: un maestro, en un aula, un día y una hora.
class BloqueClase {
  final int maestroId;

  /// 1 = lunes ... 5 = viernes (igual que DateTime.weekday).
  final int dia;

  /// 0 = primera hora del turno, 1 = segunda, etc.
  final int hora;

  /// Número de aula, de 1 a 18.
  final int aula;

  const BloqueClase({
    required this.maestroId,
    required this.dia,
    required this.hora,
    required this.aula,
  });
}
