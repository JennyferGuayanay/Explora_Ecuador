// Página: BienvenidaPagina
//
// Presentación breve con fotografía real, isotipo animado, nombre
// que aparece letra por letra y transición hacia la pantalla
// principal. Un toque permite omitirla.
//
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../componentes/isotipo.dart';
import '../tema/tema_app.dart';
import '../utilidades/animaciones.dart';
import 'pantalla_principal.dart';

class BienvenidaPagina extends StatefulWidget {
  const BienvenidaPagina({super.key});

  static const duracion = Duration(milliseconds: 2800);

  @override
  State<BienvenidaPagina> createState() => _BienvenidaPaginaState();
}

class _BienvenidaPaginaState extends State<BienvenidaPagina> {
  Timer? _temporizador;
  bool _saliendo = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _temporizador ??= Timer(
      movimientoReducido(context)
          ? const Duration(milliseconds: 1200)
          : BienvenidaPagina.duracion,
      _continuar,
    );
  }

  void _continuar() {
    if (_saliendo || !mounted) return;
    _saliendo = true;
    _temporizador?.cancel();
    Navigator.of(context).pushReplacement(
      RutaExplora(pagina: const PantallaPrincipal(), soloDesvanecer: true),
    );
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  Widget _nombre(bool reducido) {
    const palabras = ['Explora', 'Ecuador'];
    final estilo = TemaApp.titulo(
      tamano: 44,
      color: TemaApp.colorBlanco,
      peso: FontWeight.w800,
      altura: 1.05,
    );
    var retraso = 500;

    return Column(
      children: [
        for (final (i, palabra) in palabras.indexed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final letra in palabra.split(''))
                reducido
                    ? Text(letra, style: estilo)
                    : Text(
                            letra,
                            style: i == 1
                                ? estilo.copyWith(color: TemaApp.colorDorado)
                                : estilo,
                          )
                          .animate(delay: (retraso += 55).ms)
                          .fadeIn(duration: 300.ms)
                          .slideY(begin: 0.8, curve: Curves.easeOutBack)
                          .scale(begin: const Offset(0.4, 0.4)),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final reducido = movimientoReducido(context);

    Widget fondo = Image.asset(
      'assets/images/cotopaxi.jpg',
      fit: BoxFit.cover,
      cacheWidth: 1400,
    );
    Widget isotipo = const Isotipo(tamano: 104, claro: true);
    if (!reducido) {
      fondo = fondo.animate().scale(
        begin: const Offset(1.25, 1.25),
        end: const Offset(1, 1),
        duration: BienvenidaPagina.duracion,
        curve: Curves.easeOutCubic,
      );
      isotipo = isotipo
          .animate()
          .scale(
            begin: const Offset(0.2, 0.2),
            duration: 900.ms,
            curve: Curves.elasticOut,
          )
          .rotate(begin: -0.35, duration: 800.ms, curve: Curves.easeOutBack)
          .fadeIn(duration: 300.ms);
    }

    return Scaffold(
      backgroundColor: TemaApp.colorPrincipal,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _continuar,
        child: Stack(
          fit: StackFit.expand,
          children: [
            fondo,
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x6612372A),
                    Color(0xB312372A),
                    Color(0xF212372A),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  isotipo,
                  const SizedBox(height: 28),
                  FittedBox(fit: BoxFit.scaleDown, child: _nombre(reducido)),
                  const SizedBox(height: 18),
                  Container(
                    width: 60,
                    height: 3,
                    decoration: BoxDecoration(
                      color: TemaApp.colorDorado,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ).entrada(
                    context,
                    retraso: 1250,
                    escala: 0.1,
                    desplazamiento: 0,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Un país, infinitas experiencias.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: TemaApp.colorBlanco.withValues(alpha: 0.92),
                      fontSize: 16,
                      letterSpacing: 0.4,
                    ),
                  ).entrada(context, retraso: 1400, desplazamiento: 0.6),
                  const Spacer(flex: 4),
                  SizedBox(
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 4,
                        color: TemaApp.colorBlanco.withValues(alpha: 0.2),
                        alignment: Alignment.centerLeft,
                        child: reducido
                            ? null
                            : Container(color: TemaApp.colorDorado)
                                  .animate()
                                  .scaleX(
                                    begin: 0,
                                    end: 1,
                                    alignment: Alignment.centerLeft,
                                    duration: BienvenidaPagina.duracion,
                                  ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Toca para continuar',
                    style: TextStyle(
                      color: TemaApp.colorBlanco.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ).entrada(context, retraso: 1600),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
