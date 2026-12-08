// Modelo: SitioTuristico
//
// Define la clase que representa un sitio turístico de Ecuador.
// Contendrá propiedades como: id, nombre, provincia, región,
// descripción, ruta de la imagen (assets/images/) y otros datos
// informativos del lugar.

class SitioTuristico {
  final String id;
  final String nombre;
  final String ubicacion;
  final String descripcion;
  final String imagen;
  final String categoria;
  final int favoritos;

  const SitioTuristico({
    required this.id,
    required this.nombre,
    required this.ubicacion,
    required this.descripcion,
    required this.imagen,
    required this.categoria,
    required this.favoritos,
  });
}
