// Utilidades: retroalimentación
//
// Vibración háptica y mensajes (SnackBar) con el estilo de la app.
//
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../tema/tema_app.dart';

/// Vibración ligera; las plataformas sin soporte la ignoran.
void vibrarSuave() => HapticFeedback.lightImpact();

/// Vibración de selección para cambios de pestaña o categoría.
void vibrarSeleccion() => HapticFeedback.selectionClick();

void mostrarMensaje(
  BuildContext context,
  String texto, {
  IconData icono = Icons.check_circle_rounded,
  SnackBarAction? accion,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        action: accion,
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: TemaApp.colorDorado.withValues(alpha: 0.22),
                shape: BoxShape.circle,
              ),
              child: Icon(icono, color: TemaApp.colorDorado, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(texto)),
          ],
        ),
      ),
    );
}
