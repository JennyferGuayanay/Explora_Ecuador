// Servicio: FavoritosServicio
//
// Se encargará de guardar, leer y eliminar los sitios marcados como
// favoritos de forma local usando shared_preferences, para que se
// conserven entre sesiones de la aplicación.
//
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritosServicio extends ChangeNotifier {
  final SharedPreferencesAsync _preferencias = SharedPreferencesAsync();
  final Set<String> _favoritos = {};

  Future<void> cargarFavoritos() async {
    final datos = await _preferencias.getStringList('favoritos') ?? [];
    _favoritos
      ..clear()
      ..addAll(datos);
    notifyListeners();
  }

  int get cantidad => _favoritos.length;

  bool esFavorito(String id) {
    return _favoritos.contains(id);
  }

  Future<void> alternarFavorito(String id) async {
    if (_favoritos.contains(id)) {
      _favoritos.remove(id);
    } else {
      _favoritos.add(id);
    }

    notifyListeners();
    await _preferencias.setStringList('favoritos', _favoritos.toList());
  }
}

final favoritosServicio = FavoritosServicio();
