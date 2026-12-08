// Componente: Isotipo
//
// Símbolo de Explora Ecuador: sol dorado detrás de dos montañas
// nevadas y un sendero, dentro de un sello circular.
//
import 'package:material_ui/material_ui.dart';

import '../tema/tema_app.dart';

class Isotipo extends StatelessWidget {
  final double tamano;

  /// Versión clara para fondos oscuros o fotografías.
  final bool claro;

  const Isotipo({super.key, this.tamano = 48, this.claro = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: tamano,
      child: CustomPaint(painter: _PintorIsotipo(claro)),
    );
  }
}

class _PintorIsotipo extends CustomPainter {
  final bool claro;

  const _PintorIsotipo(this.claro);

  @override
  void paint(Canvas canvas, Size size) {
    final l = size.width;
    final centro = Offset(l / 2, l / 2);
    final fondo = claro ? TemaApp.colorFondo : TemaApp.colorPrincipal;
    final montana = claro ? TemaApp.colorPrincipal : TemaApp.colorFondo;

    canvas.drawCircle(centro, l / 2, Paint()..color = fondo);
    canvas.drawCircle(
      centro,
      l / 2 - l * 0.04,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = l * 0.035
        ..color = TemaApp.colorDorado,
    );

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: centro, radius: l * 0.42)),
    );

    // Sol.
    canvas.drawCircle(
      Offset(l * 0.62, l * 0.40),
      l * 0.13,
      Paint()..color = TemaApp.colorDorado,
    );

    // Montaña trasera.
    canvas.drawPath(
      Path()
        ..moveTo(l * 0.38, l * 0.86)
        ..lineTo(l * 0.66, l * 0.42)
        ..lineTo(l * 0.96, l * 0.86)
        ..close(),
      Paint()..color = TemaApp.colorSecundario,
    );

    // Montaña principal con nieve.
    final principal = Path()
      ..moveTo(l * 0.04, l * 0.86)
      ..lineTo(l * 0.40, l * 0.30)
      ..lineTo(l * 0.76, l * 0.86)
      ..close();
    canvas.drawPath(principal, Paint()..color = montana);
    canvas.drawPath(
      Path()
        ..moveTo(l * 0.40, l * 0.30)
        ..lineTo(l * 0.31, l * 0.44)
        ..lineTo(l * 0.37, l * 0.41)
        ..lineTo(l * 0.41, l * 0.46)
        ..lineTo(l * 0.45, l * 0.41)
        ..lineTo(l * 0.49, l * 0.44)
        ..close(),
      Paint()..color = claro ? TemaApp.colorFondo : TemaApp.colorDorado,
    );

    // Sendero sinuoso.
    canvas.drawPath(
      Path()
        ..moveTo(l * 0.30, l * 0.90)
        ..quadraticBezierTo(l * 0.52, l * 0.80, l * 0.40, l * 0.72)
        ..quadraticBezierTo(l * 0.30, l * 0.65, l * 0.42, l * 0.58),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = l * 0.03
        ..color = TemaApp.colorDorado,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PintorIsotipo oldDelegate) =>
      oldDelegate.claro != claro;
}
