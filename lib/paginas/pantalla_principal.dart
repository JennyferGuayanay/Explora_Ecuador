// Página: PantallaPrincipal
//
// Contenedor de las pestañas Explorar y Favoritos. Conserva el
// estado de cada pestaña (IndexedStack) y anima el cambio entre
// ellas con desplazamiento y desvanecimiento.
//
import 'package:material_ui/material_ui.dart';

import '../componentes/barra_navegacion.dart';
import '../componentes/fondo_natural.dart';
import '../utilidades/animaciones.dart';
import '../utilidades/retroalimentacion.dart';
import 'favoritos_pagina.dart';
import 'inicio_pagina.dart';

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal>
    with SingleTickerProviderStateMixin {
  int _indice = 0;
  late final AnimationController _transicion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
    value: 1,
  );

  void _cambiar(int indice) {
    if (indice == _indice) return;
    vibrarSeleccion();
    setState(() => _indice = indice);
    if (movimientoReducido(context)) {
      _transicion.value = 1;
    } else {
      _transicion.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _transicion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curva = CurvedAnimation(
      parent: _transicion,
      curve: Curves.easeOutCubic,
    );
    // Explorar entra desde la izquierda y Favoritos desde la derecha.
    final direccion = _indice == 0 ? -0.06 : 0.06;

    return Scaffold(
      extendBody: true,
      body: FondoNatural(
        child: FadeTransition(
          opacity: curva,
          child: SlideTransition(
            position: Tween(
              begin: Offset(direccion, 0),
              end: Offset.zero,
            ).animate(curva),
            child: IndexedStack(
              index: _indice,
              children: [
                InicioPagina(activa: _indice == 0),
                FavoritosPagina(
                  activa: _indice == 1,
                  alExplorar: () => _cambiar(0),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BarraNavegacion(
        indice: _indice,
        alCambiar: _cambiar,
      ),
    );
  }
}
