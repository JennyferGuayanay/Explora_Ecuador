// Componente: FondoNatural
//
// Fondo con degradado cálido, curvas topográficas, un sol tenue y
// siluetas de montañas andinas dibujadas con CustomPainter.
//
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tema/tema_app.dart';

class FondoNatural extends StatelessWidget {
  final Widget child;

  const FondoNatural({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [TemaApp.colorFondo, Color(0xFFF6F0E2), Color(0xFFEAF0E4)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: PintorPaisaje()),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class PintorPaisaje extends CustomPainter {
  const PintorPaisaje();

  @override
  void paint(Canvas canvas, Size size) {
    final ancho = size.width;
    final alto = size.height;

    // Sol tenue en la esquina superior.
    canvas.drawCircle(
      Offset(ancho * 0.88, alto * 0.07),
      math.min(ancho, 600) * 0.16,
      Paint()..color = TemaApp.colorDorado.withValues(alpha: 0.10),
    );

    // Curvas topográficas concéntricas.
    final lineas = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = TemaApp.colorSecundario.withValues(alpha: 0.09);
    _topografia(canvas, Offset(ancho * 0.92, alto * 0.06), lineas, 7);
    _topografia(canvas, Offset(ancho * 0.04, alto * 0.52), lineas, 5);

    // Cordillera lejana y cercana.
    _cordillera(
      canvas,
      size,
      alturaBase: alto * 0.86,
      picos: const [0.18, 0.05, 0.22, 0.08, 0.16],
      color: TemaApp.colorSecundario.withValues(alpha: 0.07),
    );
    _cordillera(
      canvas,
      size,
      alturaBase: alto * 0.93,
      picos: const [0.06, 0.15, 0.04, 0.12],
      color: TemaApp.colorPrincipal.withValues(alpha: 0.06),
    );
  }

  void _topografia(Canvas canvas, Offset centro, Paint pintura, int anillos) {
    for (var i = 0; i < anillos; i++) {
      final camino = Path();
      for (var paso = 0; paso <= 72; paso++) {
        final angulo = paso / 72 * 2 * math.pi;
        final radio = 40 + i * 22 + math.sin(angulo * 3 + i * 0.7) * (6 + i);
        final punto =
            centro + Offset(math.cos(angulo), math.sin(angulo)) * radio;
        paso == 0
            ? camino.moveTo(punto.dx, punto.dy)
            : camino.lineTo(punto.dx, punto.dy);
      }
      canvas.drawPath(camino..close(), pintura);
    }
  }

  void _cordillera(
    Canvas canvas,
    Size size, {
    required double alturaBase,
    required List<double> picos,
    required Color color,
  }) {
    final camino = Path()..moveTo(0, size.height);
    camino.lineTo(0, alturaBase);
    final tramo = size.width / picos.length;
    for (var i = 0; i < picos.length; i++) {
      final cima = alturaBase - size.height * picos[i] * 0.6;
      camino.lineTo(tramo * i + tramo / 2, cima);
      camino.lineTo(tramo * (i + 1), alturaBase - size.height * 0.02);
    }
    camino
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(camino, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
