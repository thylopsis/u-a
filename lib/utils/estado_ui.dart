import 'package:flutter/material.dart';

import '../models/registro_asistencia.dart';

class EstiloEstado {
  final Color texto;
  final Color fondo;
  final IconData icono;
  final String etiqueta;

  const EstiloEstado({
    required this.texto,
    required this.fondo,
    required this.icono,
    required this.etiqueta,
  });
}

const EstiloEstado estiloPresente = EstiloEstado(
  texto: Color(0xFF7FD08F),
  fondo: Color(0xFF1F3A27),
  icono: Icons.check,
  etiqueta: 'Presente',
);

const EstiloEstado estiloRetardo = EstiloEstado(
  texto: Color(0xFFEBB65E),
  fondo: Color(0xFF3D3220),
  icono: Icons.schedule,
  etiqueta: 'Retardo',
);

const EstiloEstado estiloFalta = EstiloEstado(
  texto: Color(0xFFE88C8C),
  fondo: Color(0xFF3D2124),
  icono: Icons.close,
  etiqueta: 'Falta',
);

const EstiloEstado estiloPendiente = EstiloEstado(
  texto: Color(0xFF9AA0A6),
  fondo: Color(0xFF2A2D31),
  icono: Icons.remove,
  etiqueta: 'Pendiente',
);

/// Color neutro: pendiente, sin clase o clase que todavía no empieza.
const EstiloEstado estiloNeutro = estiloPendiente;

EstiloEstado estiloDe(EstadoAsistencia? estado) {
  if (estado == EstadoAsistencia.presente) return estiloPresente;
  if (estado == EstadoAsistencia.retardo) return estiloRetardo;
  if (estado == EstadoAsistencia.falta) return estiloFalta;
  return estiloPendiente;
}

/// Si es true, una clase que el prefecto no confirma pasa sola a retardo
/// (de 10 a 15 minutos) y a falta (después de 15). Si es false, se queda
/// pendiente hasta que se confirme.
const bool marcaAutomaticaPorTiempo = true;

/// Estado que le corresponde a una clase que el prefecto todavía no confirma:
///  - primeros 10 minutos: pendiente
///  - de 10 a 15 minutos: retardo
///  - después de 15 minutos: falta
/// Devuelve null si la clase todavía no empieza.
EstadoAsistencia? estadoPorTiempo(int minutosTranscurridos) {
  if (minutosTranscurridos < 0) return null;
  if (!marcaAutomaticaPorTiempo) return EstadoAsistencia.pendiente;
  if (minutosTranscurridos < 10) return EstadoAsistencia.pendiente;
  if (minutosTranscurridos <= 15) return EstadoAsistencia.retardo;
  return EstadoAsistencia.falta;
}
