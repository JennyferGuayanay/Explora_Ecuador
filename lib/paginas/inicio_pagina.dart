import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../datos/sitios_turisticos.dart';
import '../componentes/carrusel_destacados.dart';
import '../componentes/isotipo.dart';
import '../componentes/tarjeta_sitio.dart';
import '../tema/tema_app.dart';
import '../utilidades/animaciones.dart';
import '../utilidades/iconos_turisticos.dart';
import '../utilidades/retroalimentacion.dart';

class InicioPagina extends StatefulWidget {
  /// Indica si la pestaña está visible (controla el carrusel automático).
  final bool activa;

  const InicioPagina({super.key, this.activa = true});

  @override
  State<InicioPagina> createState() => _InicioPaginaState();
}

class _InicioPaginaState extends State<InicioPagina> {
  final _controladorBusqueda = TextEditingController();
  String _busqueda = '';
  String _categoria = 'Todos';

  /// Los cinco destinos con más favoritos se muestran en el carrusel.
  static final destacados = [...sitiosTuristicos]
    ..sort((a, b) => b.favoritos.compareTo(a.favoritos))
    ..removeRange(5, sitiosTuristicos.length);

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    super.dispose();
  }

  void _seleccionarCategoria(String categoria) {
    if (categoria == _categoria) return;
    vibrarSeleccion();
    setState(() => _categoria = categoria);
  }

  void _limpiarFiltros() {
    _controladorBusqueda.clear();
    setState(() {
      _busqueda = '';
      _categoria = 'Todos';
    });
  }

  @override
  Widget build(BuildContext context) {
    final texto = _busqueda.trim().toLowerCase();
    final sitios = sitiosTuristicos.where((sitio) {
      final coincideBusqueda =
          sitio.nombre.toLowerCase().contains(texto) ||
          sitio.ubicacion.toLowerCase().contains(texto);
      final coincideCategoria =
          _categoria == 'Todos' || sitio.categoria == _categoria;
      return coincideBusqueda && coincideCategoria;
    }).toList();

    return LayoutBuilder(
      builder: (context, restricciones) {
        final ancho = restricciones.maxWidth;
        final pantallaAmplia = ancho >= 700;
        final columnas = ancho >= 1050 ? 3 : (pantallaAmplia ? 2 : 1);
        const margen = EdgeInsets.symmetric(horizontal: 20);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1150),
            child: CustomScrollView(
              slivers: [
                SliverSafeArea(
                  bottom: false,
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                          child: _encabezado(context),
                        ),
                        const SizedBox(height: 22),
                        const Padding(
                          padding: margen,
                          child: _TituloSeccion(
                            titulo: 'Destinos destacados',
                            icono: Icons.auto_awesome_rounded,
                          ),
                        ),
                        const SizedBox(height: 14),
                        CarruselDestacados(
                          sitios: destacados,
                          activo: widget.activa,
                          pantallaAmplia: pantallaAmplia,
                        ).entrada(context, retraso: 350, escala: 0.92),
                        const SizedBox(height: 26),
                        Padding(
                          padding: margen,
                          child: _buscador().entrada(context, retraso: 450),
                        ),
                        const SizedBox(height: 26),
                        const Padding(
                          padding: margen,
                          child: _TituloSeccion(
                            titulo: 'Explora por categoría',
                            icono: Icons.category_rounded,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _categorias(context),
                        const SizedBox(height: 28),
                        Padding(
                          padding: margen,
                          child: _TituloSeccion(
                            titulo: 'Destinos imperdibles',
                            icono: Icons.landscape_rounded,
                            extremo: _contador(sitios.length),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (sitios.isEmpty)
                  SliverToBoxAdapter(child: _sinResultados(context))
                else
                  SliverPadding(
                    padding: margen,
                    sliver: SliverList.builder(
                      itemCount: (sitios.length / columnas).ceil(),
                      itemBuilder: (context, fila) {
                        final tarjetas = List.generate(columnas, (columna) {
                          final i = fila * columnas + columna;
                          return Expanded(
                            child: i < sitios.length
                                ? TarjetaSitio(
                                    key: ValueKey(
                                      '${sitios[i].id}-$_categoria',
                                    ),
                                    sitio: sitios[i],
                                    indice: i,
                                  )
                                : const SizedBox(),
                          );
                        });
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 18,
                          children: tarjetas,
                        );
                      },
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _encabezado(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Isotipo(tamano: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explora Ecuador',
                    style: TemaApp.titulo(tamano: 20, peso: FontWeight.w800),
                  ),
                  Text(
                    'GUÍA DE DESTINOS',
                    style: TemaApp.etiqueta(
                      color: TemaApp.colorSecundario,
                      tamano: 9.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ).entrada(context, horizontal: true, desplazamiento: -0.2),
        const SizedBox(height: 22),
        Text('TU PRÓXIMA AVENTURA', style: TemaApp.etiqueta()).entrada(
          context,
          retraso: 100,
          horizontal: true,
          desplazamiento: -0.4,
        ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Descubre '),
              TextSpan(
                text: 'Ecuador',
                style: TemaApp.titulo(
                  tamano: 34,
                  color: TemaApp.colorSecundario,
                  peso: FontWeight.w800,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ),
          style: TemaApp.titulo(tamano: 34, peso: FontWeight.w800, altura: 1.1),
        ).entrada(context, retraso: 180, desplazamiento: 0.5, escala: 0.8),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: TemaApp.colorDorado,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'Un país, infinitas experiencias.',
                style: TextStyle(color: TemaApp.colorTextoSuave, fontSize: 14),
              ),
            ),
          ],
        ).entrada(context, retraso: 280, horizontal: true),
      ],
    );
  }

  Widget _buscador() {
    return Container(
      decoration: BoxDecoration(
        color: TemaApp.colorBlanco,
        borderRadius: BorderRadius.circular(22),
        boxShadow: TemaApp.sombra(),
        border: Border.all(color: TemaApp.colorSalvia),
      ),
      padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: TemaApp.colorArena,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.search_rounded,
              color: TemaApp.colorPrincipal,
              size: 22,
            ),
          ),
          Expanded(
            child: TextField(
              controller: _controladorBusqueda,
              onChanged: (valor) => setState(() => _busqueda = valor),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: '¿A dónde quieres viajar?',
                hintStyle: TextStyle(color: TemaApp.colorTextoSuave),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (hijo, animacion) => ScaleTransition(
              scale: animacion,
              child: RotationTransition(
                turns: Tween(begin: 0.5, end: 1.0).animate(animacion),
                child: hijo,
              ),
            ),
            child: _busqueda.isEmpty
                ? const SizedBox(width: 44, key: ValueKey('vacio'))
                : IconButton(
                    key: const ValueKey('limpiar'),
                    tooltip: 'Limpiar búsqueda',
                    onPressed: () {
                      _controladorBusqueda.clear();
                      setState(() => _busqueda = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                    color: TemaApp.colorSecundario,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _categorias(BuildContext context) {
    final reducido = movimientoReducido(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        spacing: 10,
        children: [
          for (final (i, item) in iconosCategorias.entries.indexed)
            _ChipCategoria(
              key: ValueKey('categoria-${item.key}'),
              nombre: item.key,
              icono: item.value,
              cantidad: item.key == 'Todos'
                  ? sitiosTuristicos.length
                  : sitiosTuristicos
                        .where((sitio) => sitio.categoria == item.key)
                        .length,
              seleccionado: _categoria == item.key,
              reducido: reducido,
              alPresionar: () => _seleccionarCategoria(item.key),
            ).entrada(
              context,
              retraso: 500 + i * 90,
              horizontal: true,
              desplazamiento: 0.6,
            ),
        ],
      ),
    );
  }

  Widget _contador(int cantidad) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      transitionBuilder: (hijo, animacion) => ScaleTransition(
        scale: CurvedAnimation(parent: animacion, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: animacion, child: hijo),
      ),
      child: Container(
        key: ValueKey(cantidad),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: TemaApp.colorPrincipal,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          cantidad == 1 ? '1 destino' : '$cantidad destinos',
          style: const TextStyle(
            color: TemaApp.colorDorado,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _sinResultados(BuildContext context) {
    final reducido = movimientoReducido(context);
    Widget icono = Container(
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        color: TemaApp.colorArena,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.travel_explore_rounded,
        size: 52,
        color: TemaApp.colorPrincipal,
      ),
    );
    if (!reducido) {
      icono = icono
          .animate()
          .scale(
            begin: const Offset(0.3, 0.3),
            duration: 700.ms,
            curve: Curves.elasticOut,
          )
          .rotate(begin: -0.1, duration: 700.ms, curve: Curves.easeOutBack);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 20, 30, 10),
      child: Column(
        children: [
          icono,
          const SizedBox(height: 18),
          Text(
            'No se encontraron destinos',
            textAlign: TextAlign.center,
            style: TemaApp.titulo(tamano: 21),
          ).entrada(context, retraso: 150),
          const SizedBox(height: 8),
          const Text(
            'Prueba con otro nombre, provincia o categoría.',
            textAlign: TextAlign.center,
            style: TextStyle(color: TemaApp.colorTextoSuave),
          ).entrada(context, retraso: 250),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _limpiarFiltros,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Limpiar filtros'),
          ).entrada(context, retraso: 350),
        ],
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Widget? extremo;

  const _TituloSeccion({
    required this.titulo,
    required this.icono,
    this.extremo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 20, color: TemaApp.colorDorado),
        const SizedBox(width: 8),
        Expanded(child: Text(titulo, style: TemaApp.titulo(tamano: 21))),
        ?extremo,
      ],
    );
  }
}

class _ChipCategoria extends StatelessWidget {
  final String nombre;
  final IconData icono;
  final int cantidad;
  final bool seleccionado;
  final bool reducido;
  final VoidCallback alPresionar;

  const _ChipCategoria({
    super.key,
    required this.nombre,
    required this.icono,
    required this.cantidad,
    required this.seleccionado,
    required this.reducido,
    required this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    final duracion = Duration(milliseconds: reducido ? 0 : 350);

    return Semantics(
      button: true,
      selected: seleccionado,
      child: GestureDetector(
        onTap: alPresionar,
        child:
            AnimatedContainer(
                  duration: duracion,
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                  decoration: BoxDecoration(
                    color: seleccionado
                        ? TemaApp.colorPrincipal
                        : TemaApp.colorBlanco,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: seleccionado
                          ? TemaApp.colorDorado
                          : TemaApp.colorSalvia,
                      width: 1.4,
                    ),
                    boxShadow: seleccionado ? TemaApp.sombra(1.4) : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: duracion,
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: seleccionado
                              ? TemaApp.colorDorado
                              : TemaApp.colorSalvia,
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedRotation(
                          turns: seleccionado ? 1 : 0,
                          duration: Duration(milliseconds: reducido ? 0 : 600),
                          curve: Curves.easeOutBack,
                          child: Icon(
                            icono,
                            size: 18,
                            color: TemaApp.colorPrincipal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        nombre,
                        style: TextStyle(
                          color: seleccionado
                              ? TemaApp.colorBlanco
                              : TemaApp.colorPrincipal,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$cantidad',
                        style: TextStyle(
                          color: seleccionado
                              ? TemaApp.colorDorado
                              : TemaApp.colorTextoSuave,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
                .animate(target: seleccionado ? 1 : 0)
                .scaleXY(
                  begin: 1,
                  end: 1.08,
                  duration: duracion * 2,
                  curve: Curves.elasticOut,
                ),
      ),
    );
  }
}
