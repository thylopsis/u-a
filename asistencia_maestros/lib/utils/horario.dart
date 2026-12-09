/// Estructura del turno matutino.
/// Supuesto del prototipo: 8 bloques de 60 minutos, de 8:00 a 16:00.
/// Si la estructura real cambia, solo hay que ajustar estas constantes.
const int horaInicioTurno = 8;
const int bloquesPorDia = 8;
const int duracionBloqueMin = 60;

const int totalAulas = 18;
const int totalLaboratorios = 8;

/// Minutos desde la medianoche en que empieza el bloque.
int inicioDeBloque(int bloque) =>
    horaInicioTurno * 60 + bloque * duracionBloqueMin;

int finDeBloque(int bloque) => inicioDeBloque(bloque) + duracionBloqueMin;

/// Bloque (0 a 7) que corresponde a [momento], o null si es fin de semana
/// o está fuera del turno.
int? bloqueDe(DateTime momento) {
  if (momento.weekday > DateTime.friday) return null;
  final desde = momento.hour * 60 + momento.minute - inicioDeBloque(0);
  if (desde < 0) return null;
  final bloque = desde ~/ duracionBloqueMin;
  if (bloque >= bloquesPorDia) return null;
  return bloque;
}

/// Minutos enteros que han pasado desde que empezó el bloque
/// (negativo si todavía no empieza).
int minutosTranscurridos(DateTime momento, int bloque) =>
    momento.hour * 60 + momento.minute - inicioDeBloque(bloque);

String dosDigitos(int n) => n.toString().padLeft(2, '0');

String _formatoMinutos(int minutos) =>
    '${minutos ~/ 60}:${dosDigitos(minutos % 60)}';

/// Por ejemplo "9:00–10:00".
String rangoDeBloque(int bloque) =>
    '${_formatoMinutos(inicioDeBloque(bloque))}–${_formatoMinutos(finDeBloque(bloque))}';

/// Por ejemplo "9:04:12 a. m.".
String hora12(DateTime momento) {
  final h = momento.hour % 12 == 0 ? 12 : momento.hour % 12;
  final sufijo = momento.hour < 12 ? 'a. m.' : 'p. m.';
  return '$h:${dosDigitos(momento.minute)}:${dosDigitos(momento.second)} $sufijo';
}

String fechaLarga(DateTime momento) =>
    '${nombresDia[momento.weekday - 1]}, ${momento.day} de ${nombresMes[momento.month - 1]}';

const List<String> nombresDia = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const List<String> nombresMes = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];
