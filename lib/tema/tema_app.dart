// Tema: TemaApp
//
// Identidad visual de Explora Ecuador: paleta, tipografías,
// sombras y estilos globales de los componentes de Material.
//
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class TemaApp {
  static const Color colorPrincipal = Color(0xFF12372A);
  static const Color colorSecundario = Color(0xFF436850);
  static const Color colorDorado = Color(0xFFDDA853);
  static const Color colorFondo = Color(0xFFFBF7EE);
  static const Color colorBlanco = Color(0xFFFFFFFF);
  static const Color colorTexto = Color(0xFF20352D);
  static const Color colorArena = Color(0xFFF5E7CA);
  static const Color colorSalvia = Color(0xFFE4ECDF);
  static const Color colorTextoSuave = Color(0xFF5B6B63);

  /// Las pruebas lo desactivan para no solicitar fuentes a internet y
  /// usar la tipografía local del sistema.
  static bool usarFuentesGoogle = true;

  /// Tipografía editorial (serif) para títulos y nombres de destinos.
  static TextStyle titulo({
    double tamano = 24,
    Color color = colorTexto,
    FontWeight peso = FontWeight.w700,
    double? altura,
  }) {
    final base = TextStyle(
      fontSize: tamano,
      color: color,
      fontWeight: peso,
      height: altura,
    );
    return usarFuentesGoogle
        ? GoogleFonts.playfairDisplay(textStyle: base)
        : base;
  }

  /// Etiqueta pequeña en mayúsculas con espaciado amplio.
  static TextStyle etiqueta({Color color = colorDorado, double tamano = 11}) {
    return TextStyle(
      color: color,
      fontSize: tamano,
      letterSpacing: 2,
      fontWeight: FontWeight.w700,
    );
  }

  static List<BoxShadow> sombra([double intensidad = 1]) => [
    BoxShadow(
      color: colorPrincipal.withValues(alpha: 0.10 * intensidad),
      blurRadius: 26,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: colorPrincipal.withValues(alpha: 0.05 * intensidad),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  static ThemeData get tema {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colorPrincipal,
        primary: colorPrincipal,
        secondary: colorDorado,
        surface: colorBlanco,
      ),
    );
    final textos = usarFuentesGoogle
        ? GoogleFonts.poppinsTextTheme(base.textTheme)
        : base.textTheme;
    final bordeRedondeado = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );

    return base.copyWith(
      scaffoldBackgroundColor: colorFondo,
      textTheme: textos.apply(bodyColor: colorTexto, displayColor: colorTexto),
      appBarTheme: const AppBarTheme(
        backgroundColor: colorPrincipal,
        foregroundColor: colorBlanco,
        centerTitle: true,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorPrincipal,
          foregroundColor: colorBlanco,
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          shape: bordeRedondeado,
          textStyle: textos.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorPrincipal,
          shape: bordeRedondeado,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorPrincipal,
        actionTextColor: colorDorado,
        elevation: 6,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        contentTextStyle: textos.bodyMedium?.copyWith(
          color: colorBlanco,
          fontWeight: FontWeight.w500,
        ),
        shape: bordeRedondeado,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: colorFondo,
        dragHandleColor: colorDorado,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorFondo,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      dividerTheme: DividerThemeData(
        color: colorSecundario.withValues(alpha: 0.18),
        thickness: 1,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: colorSecundario,
      ),
    );
  }
}
