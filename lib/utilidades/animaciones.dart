// Utilidades: animaciones
//
// Transiciones entre pantallas y entradas animadas reutilizables.
// Todas respetan la opción de accesibilidad "reducir movimiento".
//
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Indica si el sistema solicita reducir el movimiento.
bool movimientoReducido(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Ruta con desvanecimiento, desplazamiento y escala suave.
class RutaExplora<T> extends PageRouteBuilder<T> {
  RutaExplora({required Widget pagina, bool soloDesvanecer = false})
    : super(
        transitionDuration: const Duration(milliseconds: 550),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => pagina,
        transitionsBuilder: (context, animacion, _, hijo) {
          final curva = CurvedAnimation(
            parent: animacion,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final desvanecido = FadeTransition(opacity: curva, child: hijo);
          if (soloDesvanecer || movimientoReducido(context)) {
            return desvanecido;
          }
          return SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(curva),
            child: ScaleTransition(
              scale: Tween(begin: 0.94, end: 1.0).animate(curva),
              child: desvanecido,
            ),
          );
        },
      );
}

extension EntradaAnimada on Widget {
  /// Entrada con opacidad, desplazamiento y escala con rebote.
  Widget entrada(
    BuildContext context, {
    int retraso = 0,
    double desplazamiento = 0.25,
    double escala = 0.9,
    bool horizontal = false,
    int duracion = 650,
  }) {
    if (movimientoReducido(context)) return this;
    final tiempo = Duration(milliseconds: duracion);
    final animado = animate(delay: retraso.ms)
        .fadeIn(duration: tiempo * 0.6)
        .scale(
          begin: Offset(escala, escala),
          duration: tiempo,
          curve: Curves.easeOutBack,
        );
    return horizontal
        ? animado.slideX(
            begin: desplazamiento,
            duration: tiempo,
            curve: Curves.easeOutCubic,
          )
        : animado.slideY(
            begin: desplazamiento,
            duration: tiempo,
            curve: Curves.easeOutCubic,
          );
  }
}
