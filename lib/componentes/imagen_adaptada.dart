// Componente: ImagenAdaptada
//
// Muestra la fotografía completa, sin recortes ni deformaciones, y
// rellena el espacio sobrante con una versión difuminada de la misma.
//
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../tema/tema_app.dart';

class ImagenAdaptada extends StatelessWidget {
  final String ruta;

  const ImagenAdaptada({super.key, required this.ruta});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: ColoredBox(
        color: TemaApp.colorPrincipal,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Image.asset(ruta, fit: BoxFit.cover, cacheWidth: 300),
            ),
            ColoredBox(color: TemaApp.colorPrincipal.withValues(alpha: 0.28)),
            Image.asset(ruta, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }
}
