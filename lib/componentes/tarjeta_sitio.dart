// Componente: TarjetaSitio
//
// Tarjeta editorial con fotografía protagonista (sin recortes),
// etiquetas, favorito, efecto al presionar y entrada escalonada.
//
import 'package:material_ui/material_ui.dart';

import '../modelos/sitio_turistico.dart';
import '../paginas/detalle_pagina.dart';
import '../tema/tema_app.dart';
import '../utilidades/animaciones.dart';
import '../utilidades/iconos_turisticos.dart';
import 'boton_favorito.dart';
import 'imagen_adaptada.dart';

class TarjetaSitio extends StatefulWidget {
  final SitioTuristico sitio;
  final int indice;
  final String origen;

  const TarjetaSitio({
    super.key,
    required this.sitio,
    this.indice = 0,
    this.origen = 'inicio',
  });

  @override
  State<TarjetaSitio> createState() => _TarjetaSitioState();
}

class _TarjetaSitioState extends State<TarjetaSitio> {
  bool _presionada = false;

  void _abrirDetalle() {
    Navigator.push(
      context,
      RutaExplora(
        pagina: DetallePagina(
          sitio: widget.sitio,
          etiquetaHero: '${widget.origen}-${widget.sitio.id}',
        ),
      ),
    );
  }

  void _presionar(bool valor) {
    if (_presionada != valor) setState(() => _presionada = valor);
  }

  @override
  Widget build(BuildContext context) {
    final sitio = widget.sitio;

    final tarjeta = AnimatedScale(
      scale: _presionada ? 0.965 : 1,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 22),
        decoration: BoxDecoration(
          color: TemaApp.colorBlanco,
          borderRadius: BorderRadius.circular(28),
          boxShadow: TemaApp.sombra(_presionada ? 0.5 : 1),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _abrirDetalle,
            onTapDown: (_) => _presionar(true),
            onTapUp: (_) => _presionar(false),
            onTapCancel: () => _presionar(false),
            splashColor: TemaApp.colorDorado.withValues(alpha: 0.15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fotografia(sitio),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: TemaApp.colorSalvia,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.place_rounded,
                              size: 14,
                              color: TemaApp.colorSecundario,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              sitio.ubicacion.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TemaApp.etiqueta(
                                color: TemaApp.colorSecundario,
                                tamano: 10.5,
                              ).copyWith(letterSpacing: 1.4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        sitio.nombre,
                        style: TemaApp.titulo(tamano: 22, altura: 1.2),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        sitio.descripcion,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.55,
                          color: TemaApp.colorTextoSuave,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          BotonFavorito(sitio: sitio),
                          const Spacer(),
                          const Flexible(
                            child: Text(
                              'Explorar',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: TemaApp.colorPrincipal,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _presionada
                                  ? TemaApp.colorDorado
                                  : TemaApp.colorPrincipal,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: TemaApp.colorBlanco,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return tarjeta.entrada(
      context,
      retraso: widget.indice % 6 * 120,
      desplazamiento: 0.22,
      escala: 0.86,
      duracion: 750,
    );
  }

  Widget _fotografia(SitioTuristico sitio) {
    return Stack(
      children: [
        Hero(
          tag: '${widget.origen}-${sitio.id}',
          child: AspectRatio(
            aspectRatio: 3 / 2,
            child: ImagenAdaptada(ruta: sitio.imagen),
          ),
        ),
        Positioned(
          top: 14,
          left: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: TemaApp.colorPrincipal.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: TemaApp.colorDorado.withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  iconoCategoria(sitio.categoria),
                  size: 14,
                  color: TemaApp.colorDorado,
                ),
                const SizedBox(width: 6),
                Text(
                  sitio.categoria,
                  style: const TextStyle(
                    color: TemaApp.colorBlanco,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
