import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../modelos/sitio_turistico.dart';
import '../datos/sitios_turisticos.dart';
import '../componentes/boton_favorito.dart';
import '../componentes/boton_accion.dart';
import '../componentes/fondo_natural.dart';
import '../componentes/imagen_adaptada.dart';
import '../tema/tema_app.dart';
import '../utilidades/animaciones.dart';
import '../utilidades/iconos_turisticos.dart';
import '../utilidades/retroalimentacion.dart';

class DetallePagina extends StatelessWidget {
  final SitioTuristico sitio;
  final String? etiquetaHero;

  const DetallePagina({super.key, required this.sitio, this.etiquetaHero});

  Map<String, dynamic> get informacion => informacionDestinos[sitio.id] ?? {};

  List<String> get actividades =>
      List<String>.from(informacion['actividades'] ?? []);

  String get localidad =>
      informacion['localidad']?.toString() ?? sitio.ubicacion;

  String get recomendacion => informacion['recomendacion']?.toString() ?? '';

  String get _etiqueta => etiquetaHero ?? 'inicio-${sitio.id}';

  Future<void> _abrirMapa(BuildContext context) async {
    vibrarSuave();
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${sitio.nombre}, $localidad, ${sitio.ubicacion}',
    });

    try {
      final abierto = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
      if (!abierto && context.mounted) {
        mostrarMensaje(
          context,
          'No se pudo abrir el mapa',
          icono: Icons.map_outlined,
        );
      }
    } catch (_) {
      if (context.mounted) {
        mostrarMensaje(
          context,
          'No se pudo abrir Google Maps',
          icono: Icons.map_outlined,
        );
      }
    }
  }

  Future<void> _copiar(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: '${sitio.nombre}\n$localidad\n${sitio.descripcion}'),
    );
    vibrarSuave();
    if (!context.mounted) return;
    mostrarMensaje(
      context,
      'Información copiada',
      icono: Icons.content_copy_rounded,
    );
  }

  void _ampliarImagen(BuildContext context) {
    vibrarSeleccion();
    Navigator.push(
      context,
      RutaExplora(
        soloDesvanecer: true,
        pagina: _VisorImagen(sitio: sitio, etiquetaHero: _etiqueta),
      ),
    );
  }

  void _mostrarInformacion(BuildContext context) {
    vibrarSuave();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 550),
        reverseDuration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ),
      builder: (contexto) => _HojaInformacion(
        sitio: sitio,
        localidad: localidad,
        actividades: actividades,
        recomendacion: recomendacion,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    // Cercano a la proporción 3:2 de las fotografías para reducir franjas.
    final altoImagen = (ancho * 0.72).clamp(260.0, 460.0);

    return Scaffold(
      body: FondoNatural(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: altoImagen,
              pinned: true,
              stretch: true,
              backgroundColor: TemaApp.colorPrincipal,
              leading: _BotonCristal(
                icono: Icons.arrow_back_rounded,
                mensaje: 'Volver',
                alPresionar: () => Navigator.maybePop(context),
              ),
              actions: [
                _BotonCristal(
                  icono: Icons.fullscreen_rounded,
                  mensaje: 'Pantalla completa',
                  alPresionar: () => _ampliarImagen(context),
                ),
                const SizedBox(width: 8),
              ],
              flexibleSpace: LayoutBuilder(
                builder: (context, restricciones) {
                  final relleno = MediaQuery.paddingOf(context).top;
                  final progreso =
                      ((restricciones.maxHeight - kToolbarHeight - relleno) /
                              (altoImagen - kToolbarHeight))
                          .clamp(0.0, 1.0);
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      FlexibleSpaceBar(
                        stretchModes: const [StretchMode.zoomBackground],
                        background: GestureDetector(
                          onTap: () => _ampliarImagen(context),
                          child: Hero(
                            tag: _etiqueta,
                            child: ImagenAdaptada(ruta: sitio.imagen),
                          ),
                        ),
                      ),
                      const IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x6612372A),
                                Color(0x0012372A),
                                Color(0x0012372A),
                                Color(0x8812372A),
                              ],
                              stops: [0, 0.25, 0.7, 1],
                            ),
                          ),
                        ),
                      ),
                      // Título que aparece cuando la imagen se contrae.
                      Positioned(
                        left: 64,
                        right: 64,
                        bottom: 14,
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: (1 - progreso * 3).clamp(0.0, 1.0),
                            child: Text(
                              sitio.nombre,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TemaApp.titulo(
                                tamano: 18,
                                color: TemaApp.colorBlanco,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
                    child: _contenido(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contenido(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Etiqueta(
              icono: iconoCategoria(sitio.categoria),
              texto: sitio.categoria,
            ),
            const Spacer(),
            BotonFavorito(sitio: sitio),
          ],
        ).entrada(context, desplazamiento: 0.4),
        const SizedBox(height: 16),
        Text(
          sitio.nombre,
          style: TemaApp.titulo(tamano: 32, peso: FontWeight.w800, altura: 1.1),
        ).entrada(
          context,
          retraso: 80,
          horizontal: true,
          desplazamiento: -0.15,
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: TemaApp.colorSalvia,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.place_rounded,
                size: 18,
                color: TemaApp.colorSecundario,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localidad,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    sitio.ubicacion,
                    style: const TextStyle(color: TemaApp.colorTextoSuave),
                  ),
                ],
              ),
            ),
          ],
        ).entrada(
          context,
          retraso: 160,
          horizontal: true,
          desplazamiento: -0.15,
        ),
        const SizedBox(height: 24),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: BotonAccion(
                icono: Icons.info_outline_rounded,
                texto: 'Información',
                destacado: true,
                alPresionar: () => _mostrarInformacion(context),
              ).entrada(context, retraso: 240, escala: 0.6),
            ),
            Expanded(
              child: BotonAccion(
                icono: Icons.map_rounded,
                texto: 'Mapa',
                alPresionar: () => _abrirMapa(context),
              ).entrada(context, retraso: 320, escala: 0.6),
            ),
            Expanded(
              child: BotonAccion(
                icono: Icons.content_copy_rounded,
                texto: 'Copiar',
                alPresionar: () => _copiar(context),
              ).entrada(context, retraso: 400, escala: 0.6),
            ),
          ],
        ),
        const SizedBox(height: 30),
        const _TituloDetalle(
          texto: 'Sobre este destino',
          icono: Icons.menu_book_rounded,
        ).entrada(context, retraso: 450),
        const SizedBox(height: 12),
        Text(
          sitio.descripcion,
          style: const TextStyle(fontSize: 15, height: 1.8),
        ).entrada(context, retraso: 500),
        const SizedBox(height: 30),
        const _TituloDetalle(
          texto: '¿Qué puedes hacer?',
          icono: Icons.hiking_rounded,
        ).entrada(context, retraso: 550),
        const SizedBox(height: 14),
        for (final (i, actividad) in actividades.indexed)
          _TarjetaActividad(numero: i + 1, texto: actividad).entrada(
            context,
            retraso: 600 + i * 110,
            horizontal: true,
            desplazamiento: 0.3,
          ),
        const SizedBox(height: 18),
        _Recomendacion(texto: recomendacion).entrada(
          context,
          retraso: 650 + actividades.length * 110,
          escala: 0.85,
        ),
      ],
    );
  }
}

class _BotonCristal extends StatelessWidget {
  final IconData icono;
  final String mensaje;
  final VoidCallback alPresionar;

  const _BotonCristal({
    required this.icono,
    required this.mensaje,
    required this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(7),
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: CircleBorder(
          side: BorderSide(color: TemaApp.colorBlanco.withValues(alpha: 0.4)),
        ),
        child: IconButton(
          tooltip: mensaje,
          onPressed: alPresionar,
          icon: Icon(icono, color: TemaApp.colorBlanco),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Etiqueta({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
      decoration: BoxDecoration(
        color: TemaApp.colorPrincipal,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: TemaApp.colorDorado),
          const SizedBox(width: 6),
          Text(
            texto.toUpperCase(),
            style: TemaApp.etiqueta(
              color: TemaApp.colorBlanco,
              tamano: 10.5,
            ).copyWith(letterSpacing: 1.5),
          ),
        ],
      ),
    );
  }
}

class _TituloDetalle extends StatelessWidget {
  final String texto;
  final IconData icono;

  const _TituloDetalle({required this.texto, required this.icono});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: TemaApp.colorDorado,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icono, size: 20, color: TemaApp.colorSecundario),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: TemaApp.titulo(tamano: 20, color: TemaApp.colorPrincipal),
          ),
        ),
      ],
    );
  }
}

class _TarjetaActividad extends StatelessWidget {
  final int numero;
  final String texto;

  const _TarjetaActividad({required this.numero, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TemaApp.colorBlanco,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TemaApp.colorSalvia),
        boxShadow: TemaApp.sombra(0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: TemaApp.colorSalvia,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              iconoActividad(texto),
              color: TemaApp.colorPrincipal,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            numero.toString().padLeft(2, '0'),
            style: TemaApp.titulo(
              tamano: 18,
              color: TemaApp.colorDorado,
              peso: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Recomendacion extends StatelessWidget {
  final String texto;

  const _Recomendacion({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [TemaApp.colorPrincipal, TemaApp.colorSecundario],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: TemaApp.sombra(1.5),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: Opacity(
              opacity: 0.5,
              child: CustomPaint(painter: PintorPaisaje()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: TemaApp.colorDorado,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.tips_and_updates_rounded,
                    color: TemaApp.colorPrincipal,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CONSEJO DE VIAJE', style: TemaApp.etiqueta()),
                      const SizedBox(height: 6),
                      Text(
                        'Antes de tu visita',
                        style: TemaApp.titulo(
                          tamano: 20,
                          color: TemaApp.colorBlanco,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        texto,
                        style: TextStyle(
                          color: TemaApp.colorBlanco.withValues(alpha: 0.9),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HojaInformacion extends StatelessWidget {
  final SitioTuristico sitio;
  final String localidad;
  final List<String> actividades;
  final String recomendacion;

  const _HojaInformacion({
    required this.sitio,
    required this.localidad,
    required this.actividades,
    required this.recomendacion,
  });

  Widget _separador(IconData icono) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Icon(icono, size: 18, color: TemaApp.colorDorado),
          ),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }

  Widget _vineta(BuildContext context, String texto, int indice) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(iconoActividad(texto), color: TemaApp.colorSecundario, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(texto, style: const TextStyle(height: 1.5))),
        ],
      ),
    ).entrada(context, retraso: 450 + indice * 90, horizontal: true);
  }

  @override
  Widget build(BuildContext context) {
    final reducido = movimientoReducido(context);
    Widget insignia = Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: TemaApp.colorPrincipal,
        shape: BoxShape.circle,
      ),
      child: Icon(
        iconoCategoria(sitio.categoria),
        size: 34,
        color: TemaApp.colorDorado,
      ),
    );
    if (!reducido) {
      insignia = insignia
          .animate()
          .scale(
            begin: const Offset(0.2, 0.2),
            duration: 750.ms,
            curve: Curves.elasticOut,
          )
          .rotate(begin: -0.25, duration: 600.ms, curve: Curves.easeOutBack);
    }

    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.82,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              children: [
                Center(child: insignia),
                const SizedBox(height: 14),
                Text(
                  sitio.nombre,
                  textAlign: TextAlign.center,
                  style: TemaApp.titulo(tamano: 26, peso: FontWeight.w800),
                ).entrada(context, retraso: 120),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.place_rounded,
                      size: 16,
                      color: TemaApp.colorSecundario,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        localidad,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: TemaApp.colorTextoSuave),
                      ),
                    ),
                  ],
                ).entrada(context, retraso: 180),
                _separador(Icons.menu_book_rounded),
                const _TituloDetalle(
                  texto: 'Conoce este destino',
                  icono: Icons.landscape_rounded,
                ).entrada(context, retraso: 240, horizontal: true),
                const SizedBox(height: 12),
                Text(
                  sitio.descripcion,
                  style: const TextStyle(height: 1.7),
                ).entrada(context, retraso: 300),
                _separador(Icons.hiking_rounded),
                const _TituloDetalle(
                  texto: 'Actividades recomendadas',
                  icono: Icons.checklist_rounded,
                ).entrada(context, retraso: 380, horizontal: true),
                const SizedBox(height: 14),
                for (final (i, actividad) in actividades.indexed)
                  _vineta(context, actividad, i),
                _separador(Icons.backpack_rounded),
                const _TituloDetalle(
                  texto: 'Antes de viajar',
                  icono: Icons.tips_and_updates_rounded,
                ).entrada(context, retraso: 700, horizontal: true),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: TemaApp.colorArena,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    recomendacion,
                    style: const TextStyle(height: 1.6),
                  ),
                ).entrada(context, retraso: 760),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Entendido'),
                ).entrada(context, retraso: 820, escala: 0.7),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VisorImagen extends StatelessWidget {
  final SitioTuristico sitio;
  final String etiquetaHero;

  const _VisorImagen({required this.sitio, required this.etiquetaHero});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: Hero(
                  tag: etiquetaHero,
                  child: Image.asset(sitio.imagen, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          // La pista va debajo de la barra para no bloquear el botón Cerrar.
          Positioned(
            left: 16,
            right: 16,
            bottom: 28,
            child: IgnorePointer(
              child: SafeArea(
                top: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  heightFactor: 1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: TemaApp.colorBlanco.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.pinch_rounded,
                          color: TemaApp.colorBlanco,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Pellizca para ampliar la fotografía',
                            style: TextStyle(
                              color: TemaApp.colorBlanco,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).entrada(context, retraso: 400),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  _BotonCristal(
                    icono: Icons.close_rounded,
                    mensaje: 'Cerrar',
                    alPresionar: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sitio.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TemaApp.titulo(
                        tamano: 18,
                        color: TemaApp.colorBlanco,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
