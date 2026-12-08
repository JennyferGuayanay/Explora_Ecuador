// Componente: BarraNavegacion
//
// Barra inferior flotante con indicador dorado que se desliza hacia
// la opción seleccionada y contador animado de favoritos.
//
import 'package:material_ui/material_ui.dart';

import '../servicios/favoritos_servicio.dart';
import '../tema/tema_app.dart';
import '../utilidades/animaciones.dart';

class BarraNavegacion extends StatelessWidget {
  final int indice;
  final ValueChanged<int> alCambiar;

  const BarraNavegacion({
    super.key,
    required this.indice,
    required this.alCambiar,
  });

  @override
  Widget build(BuildContext context) {
    final duracion = Duration(
      milliseconds: movimientoReducido(context) ? 0 : 450,
    );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            height: 70,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: TemaApp.colorPrincipal,
              borderRadius: BorderRadius.circular(28),
              boxShadow: TemaApp.sombra(2.2),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedAlign(
                  duration: duracion,
                  curve: Curves.easeOutBack,
                  alignment: indice == 0
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    heightFactor: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: TemaApp.colorDorado,
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _ElementoNavegacion(
                      icono: Icons.explore_outlined,
                      iconoActivo: Icons.explore_rounded,
                      texto: 'Explorar',
                      activo: indice == 0,
                      alPresionar: () => alCambiar(0),
                      duracion: duracion,
                    ),
                    _ElementoNavegacion(
                      icono: Icons.star_outline_rounded,
                      iconoActivo: Icons.star_rounded,
                      texto: 'Favoritos',
                      activo: indice == 1,
                      alPresionar: () => alCambiar(1),
                      duracion: duracion,
                      contador: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ElementoNavegacion extends StatelessWidget {
  final IconData icono;
  final IconData iconoActivo;
  final String texto;
  final bool activo;
  final VoidCallback alPresionar;
  final Duration duracion;
  final bool contador;

  const _ElementoNavegacion({
    required this.icono,
    required this.iconoActivo,
    required this.texto,
    required this.activo,
    required this.alPresionar,
    required this.duracion,
    this.contador = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = activo
        ? TemaApp.colorPrincipal
        : TemaApp.colorBlanco.withValues(alpha: 0.75);

    return Expanded(
      child: Semantics(
        button: true,
        selected: activo,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: alPresionar,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedSwitcher(
                    duration: duracion,
                    transitionBuilder: (hijo, animacion) => RotationTransition(
                      turns: Tween(begin: 0.6, end: 1.0).animate(animacion),
                      child: ScaleTransition(scale: animacion, child: hijo),
                    ),
                    child: Icon(
                      activo ? iconoActivo : icono,
                      key: ValueKey(activo),
                      color: color,
                      size: 25,
                    ),
                  ),
                  if (contador)
                    Positioned(
                      top: -6,
                      right: -10,
                      child: _Contador(activo: activo, duracion: duracion),
                    ),
                ],
              ),
              SizedBox(width: contador ? 16 : 10),
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: duracion,
                  // Se parte del tema para conservar la tipografía.
                  style: Theme.of(context).textTheme.labelLarge!.copyWith(
                    color: color,
                    fontSize: 14,
                    fontWeight: activo ? FontWeight.w800 : FontWeight.w500,
                  ),
                  child: Text(
                    texto,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Contador extends StatelessWidget {
  final bool activo;
  final Duration duracion;

  const _Contador({required this.activo, required this.duracion});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favoritosServicio,
      builder: (context, _) {
        final cantidad = favoritosServicio.cantidad;
        return AnimatedSwitcher(
          duration: duracion,
          transitionBuilder: (hijo, animacion) => ScaleTransition(
            scale: CurvedAnimation(parent: animacion, curve: Curves.elasticOut),
            child: hijo,
          ),
          child: cantidad == 0
              ? const SizedBox.shrink(key: ValueKey(0))
              : Container(
                  key: ValueKey(cantidad),
                  constraints: const BoxConstraints(minWidth: 19),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: activo
                        ? TemaApp.colorPrincipal
                        : TemaApp.colorDorado,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: activo
                          ? TemaApp.colorDorado
                          : TemaApp.colorPrincipal,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '$cantidad',
                    semanticsLabel: '$cantidad favoritos guardados',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: activo
                          ? TemaApp.colorBlanco
                          : TemaApp.colorPrincipal,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
        );
      },
    );
  }
}
