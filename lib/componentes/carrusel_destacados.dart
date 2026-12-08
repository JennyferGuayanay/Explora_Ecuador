// Componente: CarruselDestacados
//
// Carrusel automático y manual de los destinos más valorados. El
// avance automático se pausa al deslizar, al cambiar de pestaña, al
// abrir otra pantalla o si el sistema pide reducir el movimiento.
//
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../modelos/sitio_turistico.dart';
import '../paginas/detalle_pagina.dart';
import '../tema/tema_app.dart';
import '../utilidades/animaciones.dart';
import '../utilidades/iconos_turisticos.dart';
import 'imagen_adaptada.dart';

class CarruselDestacados extends StatefulWidget {
  final List<SitioTuristico> sitios;
  final bool activo;
  final bool pantallaAmplia;

  const CarruselDestacados({
    super.key,
    required this.sitios,
    this.activo = true,
    this.pantallaAmplia = false,
  });

  @override
  State<CarruselDestacados> createState() => _CarruselDestacadosState();
}

class _CarruselDestacadosState extends State<CarruselDestacados> {
  static const _intervalo = Duration(seconds: 5);

  // Página inicial alta para permitir avanzar en ciclo infinito.
  late final int _paginaInicial = widget.sitios.length * 500;
  late PageController _controlador = _crearControlador();
  late int _pagina = _paginaInicial;
  Timer? _temporizador;

  PageController _crearControlador() => PageController(
    initialPage: _pagina,
    viewportFraction: widget.pantallaAmplia ? 0.62 : 0.88,
  );

  int get _actual => _pagina % widget.sitios.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reiniciarTemporizador();
  }

  @override
  void didUpdateWidget(CarruselDestacados anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.pantallaAmplia != widget.pantallaAmplia) {
      final viejo = _controlador;
      _controlador = _crearControlador();
      WidgetsBinding.instance.addPostFrameCallback((_) => viejo.dispose());
    }
    if (anterior.activo != widget.activo) _reiniciarTemporizador();
  }

  void _reiniciarTemporizador() {
    _temporizador?.cancel();
    _temporizador = null;
    if (!widget.activo || movimientoReducido(context)) return;
    _temporizador = Timer.periodic(_intervalo, (_) => _avanzar());
  }

  void _avanzar() {
    if (!mounted || !_controlador.hasClients) return;
    // No avanza mientras otra pantalla (detalle) está encima.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _controlador.nextPage(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
    );
  }

  void _abrir(SitioTuristico sitio) {
    Navigator.push(
      context,
      RutaExplora(
        pagina: DetallePagina(
          sitio: sitio,
          etiquetaHero: 'destacado-${sitio.id}',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alto = widget.pantallaAmplia ? 330.0 : 230.0;

    return Column(
      children: [
        SizedBox(
          height: alto,
          child: NotificationListener<ScrollNotification>(
            onNotification: (aviso) {
              // Pausa mientras el usuario desliza y reanuda al soltar.
              if (aviso is ScrollStartNotification &&
                  aviso.dragDetails != null) {
                _temporizador?.cancel();
              } else if (aviso is ScrollEndNotification) {
                _reiniciarTemporizador();
              }
              return false;
            },
            child: PageView.builder(
              controller: _controlador,
              onPageChanged: (pagina) => setState(() => _pagina = pagina),
              itemBuilder: (context, pagina) {
                final sitio = widget.sitios[pagina % widget.sitios.length];
                return AnimatedBuilder(
                  animation: _controlador,
                  builder: (context, hijo) {
                    var distancia = 0.0;
                    if (_controlador.hasClients &&
                        _controlador.position.haveDimensions) {
                      distancia = ((_controlador.page ?? 0) - pagina).abs();
                    }
                    final escala = (1 - distancia * 0.12).clamp(0.85, 1.0);
                    return Transform.scale(scale: escala, child: hijo);
                  },
                  child: _Diapositiva(
                    sitio: sitio,
                    alPresionar: () => _abrir(sitio),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.sitios.length, (i) {
            final activo = i == _actual;
            return GestureDetector(
              onTap: () => _controlador.animateToPage(
                _pagina - _actual + i,
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: activo ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: activo
                      ? TemaApp.colorDorado
                      : TemaApp.colorSecundario.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _Diapositiva extends StatelessWidget {
  final SitioTuristico sitio;
  final VoidCallback alPresionar;

  const _Diapositiva({required this.sitio, required this.alPresionar});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: TemaApp.sombra(1.4),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Material(
            color: TemaApp.colorPrincipal,
            child: InkWell(
              onTap: alPresionar,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'destacado-${sitio.id}',
                    child: ImagenAdaptada(ruta: sitio.imagen),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00000000),
                          Color(0x3312372A),
                          Color(0xE612372A),
                        ],
                        stops: [0.35, 0.55, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 18,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    iconoCategoria(sitio.categoria),
                                    size: 13,
                                    color: TemaApp.colorDorado,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'DESTACADO · ${sitio.categoria.toUpperCase()}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TemaApp.etiqueta(tamano: 10),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                sitio.nombre,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TemaApp.titulo(
                                  tamano: 23,
                                  color: TemaApp.colorBlanco,
                                  altura: 1.15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                sitio.ubicacion,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: TemaApp.colorBlanco.withValues(
                                    alpha: 0.85,
                                  ),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: TemaApp.colorDorado,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.north_east_rounded,
                            color: TemaApp.colorPrincipal,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
