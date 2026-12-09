import 'dart:async';

import 'package:flutter/material.dart';

import '../services/reloj_service.dart';
import '../utils/horario.dart';

/// Reloj que se actualiza cada segundo. Solo se redibuja él mismo.
/// Al tocarlo se puede simular otra fecha y hora (solo para pruebas).
class Reloj extends StatefulWidget {
  final bool compacto;

  const Reloj({super.key, this.compacto = false});

  @override
  State<Reloj> createState() => _RelojState();
}

class _RelojState extends State<Reloj> {
  final RelojService _servicio = RelojService.instance;
  late DateTime _ahora;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ahora = _servicio.ahora;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _ahora = _servicio.ahora);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _simular() async {
    final accion = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Simular fecha y hora'),
        content: const Text(
          'Solo para pruebas: sirve para ver cómo se comporta la app '
          'en otro día u otra hora de clase.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'cancelar'),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'real'),
            child: const Text('Usar hora real'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'elegir'),
            child: const Text('Elegir'),
          ),
        ],
      ),
    );
    if (!mounted) return;

    if (accion == 'real') {
      _servicio.restablecer();
    } else if (accion == 'elegir') {
      final fecha = await showDatePicker(
        context: context,
        initialDate: _servicio.ahora,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      );
      if (fecha == null || !mounted) return;
      final hora = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_servicio.ahora),
      );
      if (hora == null) return;
      _servicio.simular(
        DateTime(fecha.year, fecha.month, fecha.day, hora.hour, hora.minute),
      );
    }
    if (mounted) setState(() => _ahora = _servicio.ahora);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Tooltip(
      message: 'Tocar para simular otra hora (pruebas)',
      child: InkWell(
        onTap: _simular,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hora12(_ahora),
                style: (widget.compacto
                        ? tema.textTheme.titleMedium
                        : tema.textTheme.titleLarge)
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                fechaLarga(_ahora),
                style: tema.textTheme.bodySmall,
              ),
              if (_servicio.simulando)
                Text(
                  'Hora simulada',
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFFEBB65E),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
