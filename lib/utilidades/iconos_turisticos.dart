// Utilidades: iconos turísticos
//
// Asocia categorías y actividades con iconos de Material.
//
import 'package:material_ui/material_ui.dart';

const Map<String, IconData> iconosCategorias = {
  'Todos': Icons.public_rounded,
  'Naturaleza': Icons.forest_rounded,
  'Cultura': Icons.account_balance_rounded,
  'Aventura': Icons.terrain_rounded,
};

IconData iconoCategoria(String categoria) =>
    iconosCategorias[categoria] ?? Icons.explore_rounded;

/// Elige un icono según las palabras clave de la actividad.
IconData iconoActividad(String actividad) {
  final texto = actividad.toLowerCase();
  const claves = <String, IconData>{
    'fotograf': Icons.photo_camera_rounded,
    'aves': Icons.flutter_dash_rounded,
    'fauna': Icons.pets_rounded,
    'vicuña': Icons.pets_rounded,
    'cascada': Icons.water_rounded,
    'termal': Icons.hot_tub_rounded,
    'laguna': Icons.water_rounded,
    'iglesia': Icons.church_rounded,
    'museo': Icons.museum_rounded,
    'arqueol': Icons.account_balance_rounded,
    'historia': Icons.history_edu_rounded,
    'cultura': Icons.theater_comedy_rounded,
    'plaza': Icons.location_city_rounded,
    'monumento': Icons.flag_rounded,
    'bosque': Icons.forest_rounded,
    'playa': Icons.beach_access_rounded,
    'volcán': Icons.landscape_rounded,
    'sendero': Icons.hiking_rounded,
    'senderismo': Icons.hiking_rounded,
    'recorr': Icons.directions_walk_rounded,
    'biodiversidad': Icons.eco_rounded,
  };
  for (final entrada in claves.entries) {
    if (texto.contains(entrada.key)) return entrada.value;
  }
  return Icons.landscape_rounded;
}
