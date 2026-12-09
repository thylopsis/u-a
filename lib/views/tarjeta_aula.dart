import 'package:flutter/material.dart';

import '../models/bloque_clase.dart';
import '../models/maestro.dart';
import '../models/registro_asistencia.dart';
import '../utils/estado_ui.dart';
import '../utils/horario.dart';

/// Tarjeta de un aula. Muestra al maestro que tiene clase ahí en este momento.
/// Si el aula no tiene clase, la tarjeta queda desactivada.
class TarjetaAula extends StatelessWidget {
  final int aula;
  final BloqueClase? clase;
  final Maestro? maestro;
  final EstadoAsistencia? estado;
  final int? laboratorio;
  final bool seleccionada;
  final bool abierta;
  final VoidCallback alTocar;
  final VoidCallback alDobleToque;

  const TarjetaAula({
    super.key,
    required this.aula,
    required this.clase,
    required this.maestro,
    required this.estado,
    required this.laboratorio,
    required this.seleccionada,
    required this.abierta,
    required this.alTocar,
    required this.alDobleToque,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final activa = clase != null && maestro != null;
    final estilo = estiloDe(activa ? estado : null);
    final resaltada = activa && seleccionada;

    final contenido = Center(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: estilo.fondo,
              child: Icon(Icons.person_outline, size: 28, color: estilo.texto),
            ),
            const SizedBox(height: 8),
            Text(
              'Aula $aula',
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: resaltada ? tema.colorScheme.primary : null,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              activa ? maestro!.nombre : 'Sin clase',
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.bodyMedium,
            ),
            if (activa) ...[
              const SizedBox(height: 2),
              Text(
                rangoDeBloque(clase!.hora),
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall,
              ),
              if (laboratorio != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.science_outlined,
                        size: 14,
                        color: tema.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Laboratorio $laboratorio',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              ChipEstado(estilo: estilo),
            ],
          ],
        ),
      ),
    );

    return Opacity(
      opacity: activa ? 1 : 0.4,
      child: Card(
        color: resaltada ? const Color(0xFF1C2A44) : null,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: resaltada
                ? tema.colorScheme.primary
                : tema.colorScheme.outlineVariant,
            width: resaltada ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: activa ? alTocar : null,
          onDoubleTap: activa ? alDobleToque : null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              contenido,
              if (activa && abierta)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(
                    Icons.check_circle,
                    size: 20,
                    color: tema.colorScheme.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChipEstado extends StatelessWidget {
  final EstiloEstado estilo;

  const ChipEstado({super.key, required this.estilo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: estilo.fondo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(estilo.icono, size: 14, color: estilo.texto),
          const SizedBox(width: 4),
          Text(
            estilo.etiqueta,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: estilo.texto,
            ),
          ),
        ],
      ),
    );
  }
}
