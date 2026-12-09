import 'package:flutter/foundation.dart';

/// Reloj de la app. Normalmente es la hora real, pero se puede simular
/// otra fecha y hora para probar el prototipo fuera del horario de clases.
class RelojService extends ChangeNotifier {
  RelojService._();
  static final RelojService instance = RelojService._();

  Duration _desfase = Duration.zero;

  DateTime get ahora => DateTime.now().add(_desfase);

  bool get simulando => _desfase != Duration.zero;

  void simular(DateTime objetivo) {
    _desfase = objetivo.difference(DateTime.now());
    notifyListeners();
  }

  void restablecer() {
    _desfase = Duration.zero;
    notifyListeners();
  }
}
