// Componente: BotonAccion
//
// Botón de la fila de acciones del detalle (Información, Mapa,
// Copiar): icono en círculo, etiqueta y efecto de pulsación.
//
import 'package:material_ui/material_ui.dart';

import '../tema/tema_app.dart';

class BotonAccion extends StatefulWidget {
  final IconData icono;
  final String texto;
  final VoidCallback? alPresionar;

  /// Variante destacada con fondo verde bosque.
  final bool destacado;

  const BotonAccion({
    super.key,
    required this.icono,
    required this.texto,
    this.alPresionar,
    this.destacado = false,
  });

  @override
  State<BotonAccion> createState() => _BotonAccionState();
}

class _BotonAccionState extends State<BotonAccion> {
  bool _presionado = false;

  void _presionar(bool valor) {
    if (_presionado != valor) setState(() => _presionado = valor);
  }

  @override
  Widget build(BuildContext context) {
    final fondo = widget.destacado
        ? TemaApp.colorPrincipal
        : TemaApp.colorBlanco;
    final colorTexto = widget.destacado
        ? TemaApp.colorBlanco
        : TemaApp.colorPrincipal;

    return AnimatedScale(
      scale: _presionado ? 0.92 : 1,
      duration: const Duration(milliseconds: 140),
      child: Material(
        color: fondo,
        borderRadius: BorderRadius.circular(22),
        elevation: _presionado ? 1 : 4,
        shadowColor: TemaApp.colorPrincipal.withValues(alpha: 0.25),
        child: InkWell(
          onTap: widget.alPresionar,
          onTapDown: (_) => _presionar(true),
          onTapUp: (_) => _presionar(false),
          onTapCancel: () => _presionar(false),
          borderRadius: BorderRadius.circular(22),
          splashColor: TemaApp.colorDorado.withValues(alpha: 0.25),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: widget.destacado
                        ? TemaApp.colorDorado
                        : (_presionado
                              ? TemaApp.colorArena
                              : TemaApp.colorSalvia),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.icono,
                    size: 22,
                    color: TemaApp.colorPrincipal,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorTexto,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
