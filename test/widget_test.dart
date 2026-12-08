import 'package:explora_ecuador/componentes/carrusel_destacados.dart';
import 'package:explora_ecuador/componentes/tarjeta_sitio.dart';
import 'package:explora_ecuador/main.dart';
import 'package:explora_ecuador/servicios/favoritos_servicio.dart';
import 'package:explora_ecuador/tema/tema_app.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const tamanoTelefono = Size(390, 844);
const tamanoPequeno = Size(320, 568);
const tamanoAmplio = Size(1280, 800);

/// Abre la aplicación con un tamaño de pantalla determinado.
Future<void> abrirApp(
  WidgetTester tester, {
  bool bienvenida = false,
  Size tamano = tamanoTelefono,
}) async {
  tester.view
    ..physicalSize = tamano
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ExploraEcuador(mostrarBienvenida: bienvenida));
  await tester.pump(const Duration(seconds: 2));
}

/// Desmonta la app y deja transcurrir los retardos de las animaciones
/// para comprobar que no queden temporizadores pendientes.
Future<void> cerrarApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

/// Desplaza la vista para dejar el elemento lejos de la barra flotante.
/// Los elementos aún no pintados deben buscarse con skipOffstage: false.
Future<void> mostrar(WidgetTester tester, Finder elemento) async {
  await Scrollable.ensureVisible(tester.element(elemento), alignment: 0.4);
  await tester.pumpAndSettle();
}

/// Desplaza la ventana inferior hasta el botón "Entendido" y lo pulsa.
Future<void> cerrarInformacion(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Entendido'),
    200,
    scrollable: find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Entendido'));
  await tester.pumpAndSettle();
}

Finder chip(String categoria) =>
    find.byKey(ValueKey('categoria-$categoria'), skipOffstage: false);

Future<void> buscar(WidgetTester tester, String texto) async {
  await tester.enterText(find.byType(TextField), texto);
  await tester.pumpAndSettle();
}

void main() {
  // El servicio global toma la plataforma al crearse, por eso se
  // configura una sola vez y se limpia antes de cada prueba.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();

  setUp(() async {
    // Sin solicitudes de fuentes a internet durante las pruebas.
    TemaApp.usarFuentesGoogle = false;
    await SharedPreferencesAsync().clear();
    await favoritosServicio.cargarFavoritos();
  });

  testWidgets('La bienvenida muestra la marca y pasa a la pantalla principal', (
    tester,
  ) async {
    await abrirApp(tester, bienvenida: true);

    expect(find.text('Un país, infinitas experiencias.'), findsOneWidget);
    expect(find.text('Toca para continuar'), findsOneWidget);
    expect(find.text('Destinos imperdibles'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Destinos imperdibles'), findsOneWidget);
    expect(find.text('Descubre Ecuador', findRichText: true), findsOneWidget);
    expect(find.text('Explorar'), findsWidgets);
    expect(find.text('Favoritos'), findsOneWidget);
    await cerrarApp(tester);
  });

  testWidgets('Un toque permite omitir la bienvenida', (tester) async {
    await abrirApp(tester, bienvenida: true);
    await tester.tap(find.text('Toca para continuar'));
    await tester.pumpAndSettle();

    expect(find.text('Destinos destacados'), findsOneWidget);
    await cerrarApp(tester);
  });

  testWidgets('Los filtros y el buscador actualizan el número de destinos', (
    tester,
  ) async {
    await abrirApp(tester);
    expect(find.text('10 destinos'), findsOneWidget);

    await mostrar(tester, chip('Cultura'));
    await tester.tap(chip('Cultura'));
    await tester.pumpAndSettle();
    expect(find.text('3 destinos'), findsOneWidget);

    await mostrar(tester, chip('Aventura'));
    await tester.tap(chip('Aventura'));
    await tester.pumpAndSettle();
    expect(find.text('3 destinos'), findsOneWidget);

    await mostrar(tester, chip('Naturaleza'));
    await tester.tap(chip('Naturaleza'));
    await tester.pumpAndSettle();
    expect(find.text('4 destinos'), findsOneWidget);

    // Mindo es de Naturaleza; Ingapirca (Cultura) no aparece aquí.
    await buscar(tester, 'Mindo');
    expect(find.text('1 destino'), findsOneWidget);
    await buscar(tester, 'Ingapirca');
    expect(find.text('No se encontraron destinos'), findsOneWidget);

    await mostrar(tester, find.text('Limpiar filtros', skipOffstage: false));
    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('10 destinos'), findsOneWidget);

    // La búsqueda también considera la provincia.
    await buscar(tester, 'pichincha');
    expect(find.text('3 destinos'), findsOneWidget);
    await cerrarApp(tester);
  });

  testWidgets('La estrella agrega y quita favoritos con su contador', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await abrirApp(tester);
    await buscar(tester, 'Quilotoa');

    final agregar = find.byTooltip('Agregar favorito', skipOffstage: false);
    expect(agregar, findsOneWidget);
    await mostrar(tester, agregar);
    expect(find.text('40'), findsOneWidget);
    await tester.tap(agregar);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Quitar favorito'), findsOneWidget);
    expect(find.text('41'), findsOneWidget);
    expect(favoritosServicio.esFavorito('1'), isTrue);
    expect(
      find.bySemanticsLabel(RegExp('1 favoritos guardados')),
      findsOneWidget,
      reason: 'La barra muestra el contador de favoritos',
    );

    // El cambio se guarda con shared_preferences.
    final guardados = await SharedPreferencesAsync().getStringList('favoritos');
    expect(guardados, contains('1'));

    await tester.tap(find.byTooltip('Quitar favorito'));
    await tester.pumpAndSettle();

    expect(find.text('40'), findsOneWidget);
    expect(favoritosServicio.esFavorito('1'), isFalse);
    expect(
      find.bySemanticsLabel(RegExp('1 favoritos guardados')),
      findsNothing,
    );
    semantica.dispose();
    await cerrarApp(tester);
  });

  testWidgets('La navegación cambia entre Explorar y Favoritos', (
    tester,
  ) async {
    await abrirApp(tester);

    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('Mis favoritos'), findsOneWidget);
    expect(find.text('0 destinos guardados'), findsOneWidget);
    expect(find.text('Tu próxima aventura te espera'), findsOneWidget);
    expect(find.text('Destinos imperdibles'), findsNothing);

    await tester.tap(find.text('Explorar destinos'));
    await tester.pumpAndSettle();
    expect(find.text('Destinos imperdibles'), findsOneWidget);
    expect(find.text('Mis favoritos'), findsNothing);

    // Agregar un favorito y verlo en la pestaña Favoritos.
    await buscar(tester, 'Mindo');
    await mostrar(
      tester,
      find.byTooltip('Agregar favorito', skipOffstage: false),
    );
    await tester.tap(find.byTooltip('Agregar favorito', skipOffstage: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('1 destino guardado'), findsOneWidget);
    expect(find.byType(TarjetaSitio), findsOneWidget);

    // Retirarlo desde la propia pestaña muestra de nuevo el estado vacío.
    await tester.tap(find.byTooltip('Quitar favorito'));
    await tester.pumpAndSettle();
    expect(find.text('Tu próxima aventura te espera'), findsOneWidget);
    await cerrarApp(tester);
  });

  testWidgets(
    'Deslizar una tarjeta de favoritos la retira y se puede deshacer',
    (tester) async {
      await favoritosServicio.alternarFavorito('4');
      await abrirApp(tester);

      await tester.tap(find.text('Favoritos'));
      await tester.pumpAndSettle();
      expect(find.text('1 destino guardado'), findsOneWidget);

      await tester.drag(find.byType(TarjetaSitio), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(favoritosServicio.esFavorito('4'), isFalse);
      expect(
        find.text('Islas Galápagos se retiró de favoritos'),
        findsOneWidget,
      );

      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();
      expect(favoritosServicio.esFavorito('4'), isTrue);
      expect(find.text('1 destino guardado'), findsOneWidget);
      await cerrarApp(tester);
    },
  );

  testWidgets('El carrusel y las tarjetas abren el detalle del destino', (
    tester,
  ) async {
    final copiado = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (llamada) async {
        if (llamada.method == 'Clipboard.setData') {
          copiado.add((llamada.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await abrirApp(tester);

    final diapositiva = find.descendant(
      of: find.byType(CarruselDestacados),
      matching: find.text('Islas Galápagos'),
    );
    expect(diapositiva, findsOneWidget);
    await tester.tap(diapositiva);
    await tester.pumpAndSettle();

    expect(find.text('Sobre este destino'), findsOneWidget);
    expect(find.text('Archipiélago de Galápagos'), findsOneWidget);
    expect(find.text('Información'), findsOneWidget);

    // Ventana de información.
    await tester.tap(find.text('Información'));
    await tester.pumpAndSettle();
    expect(find.text('Actividades recomendadas'), findsOneWidget);
    await cerrarInformacion(tester);
    expect(find.text('Actividades recomendadas'), findsNothing);

    // Copiar al portapapeles con mensaje de confirmación.
    await tester.tap(find.text('Copiar'));
    await tester.pumpAndSettle();
    expect(find.text('Información copiada'), findsOneWidget);
    expect(copiado.single, startsWith('Islas Galápagos'));

    // Pantalla completa con zoom.
    await tester.tap(find.byTooltip('Pantalla completa'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Destinos imperdibles'), findsOneWidget);

    // Abrir desde una tarjeta del listado.
    await buscar(tester, 'Mindo');
    await mostrar(tester, find.byType(TarjetaSitio, skipOffstage: false));
    await tester.tap(find.byType(TarjetaSitio));
    await tester.pumpAndSettle();
    expect(find.text('Mindo, cantón San Miguel de los Bancos'), findsOneWidget);
    await cerrarApp(tester);
  });

  testWidgets('El carrusel avanza automáticamente', (tester) async {
    await abrirApp(tester);
    final carrusel = find.byType(CarruselDestacados);
    expect(
      find.descendant(of: carrusel, matching: find.text('Islas Galápagos')),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final pagina = tester.widget<PageView>(
      find.descendant(of: carrusel, matching: find.byType(PageView)),
    );
    expect(pagina.controller!.page!.round() % 5, 1);
    await cerrarApp(tester);
  });

  for (final (nombre, tamano) in [
    ('pequeña', tamanoPequeno),
    ('amplia', tamanoAmplio),
  ]) {
    testWidgets('No hay desbordamientos en pantalla $nombre', (tester) async {
      await abrirApp(tester, bienvenida: true, tamano: tamano);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      await mostrar(
        tester,
        find.byType(TarjetaSitio, skipOffstage: false).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TarjetaSitio).first);
      await tester.pumpAndSettle();
      await mostrar(tester, find.text('Información', skipOffstage: false));
      await tester.tap(find.text('Información'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await cerrarInformacion(tester);
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Favoritos'));
      await tester.pumpAndSettle();
      expect(find.text('Explorar destinos'), findsOneWidget);
      await cerrarApp(tester);
    });
  }

  testWidgets('Respeta la opción de reducir movimiento', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await abrirApp(tester);
    await tester.pump(const Duration(seconds: 6));
    final pagina = tester.widget<PageView>(
      find.descendant(
        of: find.byType(CarruselDestacados),
        matching: find.byType(PageView),
      ),
    );
    // Sin avance automático del carrusel.
    expect(pagina.controller!.page!.round() % 5, 0);
    await cerrarApp(tester);
  });
}
