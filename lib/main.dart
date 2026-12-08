import 'package:material_ui/material_ui.dart';

import 'paginas/bienvenida_pagina.dart';
import 'paginas/pantalla_principal.dart';
import 'servicios/favoritos_servicio.dart';
import 'tema/tema_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await favoritosServicio.cargarFavoritos();
  runApp(const ExploraEcuador());
}

class ExploraEcuador extends StatelessWidget {
  /// Permite omitir la bienvenida (por ejemplo, en pruebas).
  final bool mostrarBienvenida;

  const ExploraEcuador({super.key, this.mostrarBienvenida = true});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Explora Ecuador',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.tema,
      home: mostrarBienvenida
          ? const BienvenidaPagina()
          : const PantallaPrincipal(),
    );
  }
}
