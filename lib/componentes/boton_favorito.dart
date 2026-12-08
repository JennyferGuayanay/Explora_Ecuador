// Componente: BotonFavorito
//
// Píldora con estrella que gira y se expande al marcarse, onda
// dorada de confirmación y contador que se desliza al cambiar.
//
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../modelos/sitio_turistico.dart';
import '../servicios/favoritos_servicio.dart';
import '../tema/tema_app.dart';
import '../utilidades/animaciones.dart';
import '../utilidades/retroalimentacion.dart';

class BotonFavorito extends StatefulWidget {
  final SitioTuristico sitio;

  /// Variante translúcida para colocarse sobre fotografías.
  final bool sobreImagen;

  const BotonFavorito({
    super.key,
    required this.sitio,
    this.sobreImagen = false,
  });

  @override
  State<BotonFavorito> createState() => _BotonFavoritoState();
}

class _BotonFavoritoState extends State<BotonFavorito> {
  bool _guardando = false;
  int _animacion = 0;

  Future<void> _alternar() async {
    if (_guardando) return;
    final agregando = !favoritosServicio.esFavorito(widget.sitio.id);
    agregando ? vibrarSuave() : vibrarSeleccion();

    setState(() {
      _guardando = true;
      _animacion++;
    });

    try {
      await favoritosServicio.alternarFavorito(widget.sitio.id);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _estrella(bool favorito, bool reducido) {
    final icono = Icon(
      favorito ? Icons.star_rounded : Icons.star_outline_rounded,
      color: favorito
          ? TemaApp.colorDorado
          : (widget.sobreImagen
                ? TemaApp.colorBlanco
                : TemaApp.colorSecundario),
      size: 26,
    );
    if (reducido || _animacion == 0) return icono;

    // Al marcar: giro completo con expansión elástica.
    // Al desmarcar: pequeña sacudida y encogimiento.
    final animado = icono.animate(key: ValueKey(_animacion));
    return favorito
        ? animado
              .rotate(
                begin: -0.5,
                end: 0,
                duration: 550.ms,
                curve: Curves.easeOutBack,
              )
              .scale(
                begin: const Offset(0.3, 0.3),
                end: const Offset(1, 1),
                duration: 700.ms,
                curve: Curves.elasticOut,
              )
        : animado
              .shake(hz: 5, rotation: 0.12, duration: 380.ms)
              .scale(begin: const Offset(1.3, 1.3), end: const Offset(1, 1));
  }

  @override
  Widget build(BuildContext context) {
    final reducido = movimientoReducido(context);

    return ListenableBuilder(
      listenable: favoritosServicio,
      builder: (context, _) {
        final favorito = favoritosServicio.esFavorito(widget.sitio.id);
        final total = widget.sitio.favoritos + (favorito ? 1 : 0);
        final colorTexto = widget.sobreImagen && !favorito
            ? TemaApp.colorBlanco
            : TemaApp.colorPrincipal;

        return Tooltip(
          message: favorito ? 'Quitar favorito' : 'Agregar favorito',
          child: Semantics(
            button: true,
            toggled: favorito,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _guardando ? null : _alternar,
                borderRadius: BorderRadius.circular(30),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
                  decoration: BoxDecoration(
                    color: favorito
                        ? TemaApp.colorArena
                        : (widget.sobreImagen
                              ? Colors.black.withValues(alpha: 0.32)
                              : TemaApp.colorBlanco),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: favorito
                          ? TemaApp.colorDorado
                          : (widget.sobreImagen
                                ? TemaApp.colorBlanco.withValues(alpha: 0.5)
                                : TemaApp.colorSalvia),
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: 32,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            if (favorito && _animacion > 0 && !reducido)
                              Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: TemaApp.colorDorado,
                                        width: 3,
                                      ),
                                    ),
                                  )
                                  .animate(key: ValueKey('onda$_animacion'))
                                  .scale(
                                    begin: const Offset(0.4, 0.4),
                                    end: const Offset(1.9, 1.9),
                                    duration: 550.ms,
                                    curve: Curves.easeOut,
                                  )
                                  .fadeOut(duration: 550.ms),
                            _estrella(favorito, reducido),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      AnimatedSwitcher(
                        duration: Duration(milliseconds: reducido ? 0 : 420),
                        transitionBuilder: (hijo, animacion) {
                          final entra = hijo.key == ValueKey(total);
                          // El número nuevo sube si aumenta y baja si disminuye.
                          final direccion =
                              (favorito ? 1.0 : -1.0) * (entra ? 1 : -1);
                          return ClipRect(
                            child: SlideTransition(
                              position:
                                  Tween(
                                    begin: Offset(0, 0.9 * direccion),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: animacion,
                                      curve: Curves.easeOutBack,
                                    ),
                                  ),
                              child: FadeTransition(
                                opacity: animacion,
                                child: hijo,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          '$total',
                          key: ValueKey(total),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: colorTexto,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
