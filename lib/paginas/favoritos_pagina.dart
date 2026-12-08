import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../datos/sitios_turisticos.dart';
import '../modelos/sitio_turistico.dart';
import '../servicios/favoritos_servicio.dart';
import '../componentes/isotipo.dart';
import '../componentes/tarjeta_sitio.dart';
import '../tema/tema_app.dart';
import '../utilidades/animaciones.dart';
import '../utilidades/retroalimentacion.dart';

class FavoritosPagina extends StatefulWidget {
  /// Indica si la pestaña está visible, para repetir su entrada animada.
  final bool activa;

  /// Acción del botón "Explorar destinos" del estado vacío.
  final VoidCallback? alExplorar;

  const FavoritosPagina({super.key, this.activa = true, this.alExplorar});

  @override
  State<FavoritosPagina> createState() => _FavoritosPaginaState();
}

class _FavoritosPaginaState extends State<FavoritosPagina> {
  final _claveLista = GlobalKey<SliverAnimatedListState>();
  late List<SitioTuristico> _favoritos = _leerFavoritos();

  List<SitioTuristico> _leerFavoritos() => sitiosTuristicos
      .where((sitio) => favoritosServicio.esFavorito(sitio.id))
      .toList();

  @override
  void initState() {
    super.initState();
    favoritosServicio.addListener(_sincronizar);
  }

  @override
  void dispose() {
    favoritosServicio.removeListener(_sincronizar);
    super.dispose();
  }

  /// Compara la lista mostrada con la guardada y anima las diferencias.
  void _sincronizar() {
    final nuevos = _leerFavoritos();
    final lista = _claveLista.currentState;

    if (lista == null || _favoritos.isEmpty || nuevos.isEmpty) {
      setState(() => _favoritos = nuevos);
      return;
    }

    for (var i = _favoritos.length - 1; i >= 0; i--) {
      if (!nuevos.contains(_favoritos[i])) {
        final retirado = _favoritos.removeAt(i);
        lista.removeItem(
          i,
          (context, animacion) => _salida(retirado, animacion),
          duration: const Duration(milliseconds: 450),
        );
      }
    }
    for (var i = 0; i < nuevos.length; i++) {
      if (!_favoritos.contains(nuevos[i])) {
        _favoritos.insert(i, nuevos[i]);
        lista.insertItem(i, duration: const Duration(milliseconds: 500));
      }
    }
    setState(() {});
  }

  Widget _salida(SitioTuristico sitio, Animation<double> animacion) {
    final curva = CurvedAnimation(parent: animacion, curve: Curves.easeInOut);
    return IgnorePointer(
      child: HeroMode(
        enabled: false,
        child: SizeTransition(
          sizeFactor: curva,
          child: ScaleTransition(
            scale: Tween(begin: 0.8, end: 1.0).animate(curva),
            child: FadeTransition(
              opacity: curva,
              child: TarjetaSitio(sitio: sitio, origen: 'retirado'),
            ),
          ),
        ),
      ),
    );
  }

  /// Retira el favorito al deslizar la tarjeta y permite deshacerlo.
  void _descartar(SitioTuristico sitio) {
    final indice = _favoritos.indexOf(sitio);
    if (indice < 0) return;
    vibrarSuave();
    _favoritos.removeAt(indice);
    _claveLista.currentState?.removeItem(
      indice,
      (_, _) => const SizedBox.shrink(),
      duration: Duration.zero,
    );
    favoritosServicio.alternarFavorito(sitio.id);
    mostrarMensaje(
      context,
      '${sitio.nombre} se retiró de favoritos',
      icono: Icons.star_outline_rounded,
      accion: SnackBarAction(
        label: 'Deshacer',
        onPressed: () {
          if (!favoritosServicio.esFavorito(sitio.id)) {
            favoritosServicio.alternarFavorito(sitio.id);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vacio = _favoritos.isEmpty;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: CustomScrollView(
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                sliver: SliverToBoxAdapter(
                  child: KeyedSubtree(
                    key: ValueKey('encabezado-${widget.activa}'),
                    child: _encabezado(context),
                  ),
                ),
              ),
            ),
            if (vacio)
              SliverFillRemaining(
                hasScrollBody: false,
                child: KeyedSubtree(
                  key: ValueKey('vacio-${widget.activa}'),
                  child: _EstadoVacio(alExplorar: widget.alExplorar),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverAnimatedList(
                  key: _claveLista,
                  initialItemCount: _favoritos.length,
                  itemBuilder: (context, indice, animacion) =>
                      _elemento(_favoritos[indice], indice, animacion),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _elemento(
    SitioTuristico sitio,
    int indice,
    Animation<double> animacion,
  ) {
    final curva = CurvedAnimation(parent: animacion, curve: Curves.easeOutBack);
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: animacion, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween(begin: 0.7, end: 1.0).animate(curva),
        child: Dismissible(
          key: ValueKey('descartar-${sitio.id}'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _descartar(sitio),
          background: Container(
            margin: const EdgeInsets.only(bottom: 22),
            padding: const EdgeInsets.symmetric(horizontal: 28),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: TemaApp.colorArena,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: TemaApp.colorDorado),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  color: TemaApp.colorPrincipal,
                  size: 30,
                ),
                SizedBox(height: 4),
                Text(
                  'Retirar',
                  style: TextStyle(
                    color: TemaApp.colorPrincipal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          child: TarjetaSitio(
            key: ValueKey('favorito-${sitio.id}'),
            sitio: sitio,
            indice: indice,
            origen: 'favoritos',
          ),
        ),
      ),
    );
  }

  Widget _encabezado(BuildContext context) {
    final cantidad = _favoritos.length;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [TemaApp.colorPrincipal, TemaApp.colorSecundario],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: TemaApp.sombra(1.5),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            bottom: -40,
            child: Opacity(
              opacity: 0.18,
              child: const Isotipo(tamano: 170, claro: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MI COLECCIÓN', style: TemaApp.etiqueta()),
                const SizedBox(height: 6),
                Text(
                  'Mis favoritos',
                  style: TemaApp.titulo(
                    tamano: 30,
                    color: TemaApp.colorBlanco,
                    peso: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: TemaApp.colorDorado,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        color: TemaApp.colorPrincipal,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 450),
                        transitionBuilder: (hijo, animacion) => ScaleTransition(
                          scale: CurvedAnimation(
                            parent: animacion,
                            curve: Curves.elasticOut,
                          ),
                          child: hijo,
                        ),
                        child: Text(
                          cantidad == 1
                              ? '1 destino guardado'
                              : '$cantidad destinos guardados',
                          key: ValueKey(cantidad),
                          style: const TextStyle(
                            color: TemaApp.colorBlanco,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (cantidad > 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Desliza una tarjeta hacia la izquierda para retirarla.',
                    style: TextStyle(
                      color: TemaApp.colorBlanco.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ).entrada(context, horizontal: true, desplazamiento: -0.15, escala: 0.9);
  }
}

class _EstadoVacio extends StatelessWidget {
  final VoidCallback? alExplorar;

  const _EstadoVacio({this.alExplorar});

  @override
  Widget build(BuildContext context) {
    final reducido = movimientoReducido(context);

    Widget estrella = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: TemaApp.colorDorado,
        shape: BoxShape.circle,
        border: Border.all(color: TemaApp.colorFondo, width: 4),
      ),
      child: const Icon(
        Icons.star_rounded,
        color: TemaApp.colorPrincipal,
        size: 30,
      ),
    );
    Widget sello = const Isotipo(tamano: 150);
    if (!reducido) {
      sello = sello
          .animate()
          .scale(
            begin: const Offset(0.3, 0.3),
            duration: 900.ms,
            curve: Curves.elasticOut,
          )
          .fadeIn(duration: 300.ms);
      estrella = estrella
          .animate(delay: 450.ms)
          .scale(
            begin: const Offset(0, 0),
            duration: 700.ms,
            curve: Curves.elasticOut,
          )
          .rotate(begin: -1, duration: 700.ms, curve: Curves.easeOutBack)
          .then(delay: 200.ms)
          .shake(hz: 4, rotation: 0.08, duration: 500.ms);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 0, 30, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 220,
            height: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: TemaApp.colorArena.withValues(alpha: 0.6),
                  ),
                ),
                sello,
                Positioned(right: 12, top: 6, child: estrella),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Tu próxima aventura te espera',
            textAlign: TextAlign.center,
            style: TemaApp.titulo(tamano: 24, peso: FontWeight.w800),
          ).entrada(context, retraso: 250),
          const SizedBox(height: 10),
          const Text(
            'Marca tus destinos favoritos con la estrella y construye tu '
            'lista de lugares por descubrir.',
            textAlign: TextAlign.center,
            style: TextStyle(color: TemaApp.colorTextoSuave, height: 1.5),
          ).entrada(context, retraso: 350),
          const SizedBox(height: 22),
          if (alExplorar != null)
            FilledButton.icon(
              onPressed: alExplorar,
              icon: const Icon(Icons.explore_rounded),
              label: const Text('Explorar destinos'),
            ).entrada(context, retraso: 500, escala: 0.6),
        ],
      ),
    );
  }
}
