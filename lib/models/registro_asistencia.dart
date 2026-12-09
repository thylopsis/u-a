/// [pendiente] no se guarda: es el estado de una clase que todavía no se confirma.
enum EstadoAsistencia { pendiente, presente, retardo, falta }

/// Asistencia confirmada por el prefecto para una clase.
class RegistroAsistencia {
  final EstadoAsistencia estado;

  /// Laboratorio al que asistió (1 a 8), o null si no fue a ninguno.
  final int? laboratorio;

  final String nota;

  const RegistroAsistencia({
    required this.estado,
    this.laboratorio,
    this.nota = '',
  });
}
