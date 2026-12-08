// Datos: sitios turísticos
//
// Contendrá la lista local (sin backend ni APIs externas) con los
// 10 sitios turísticos de Ecuador, construidos a partir del modelo
// SitioTuristico (lib/modelos/sitio_turistico.dart).
//
import '../modelos/sitio_turistico.dart';

const List<SitioTuristico> sitiosTuristicos = [
  SitioTuristico(
    id: '1',
    nombre: 'Laguna del Quilotoa',
    ubicacion: 'Cotopaxi, Ecuador',
    descripcion: 'Laguna de origen volcánico reconocida por sus aguas turquesas y paisajes andinos. Es ideal para practicar senderismo y disfrutar de la naturaleza.',
    imagen: 'assets/images/quilotoa.jpg',
    categoria: 'Naturaleza',
    favoritos: 40,
  ),
  SitioTuristico(
    id: '2',
    nombre: 'Mitad del Mundo',
    ubicacion: 'Pichincha, Ecuador',
    descripcion: 'Complejo turístico dedicado a la línea ecuatorial, con monumentos, museos y espacios culturales que permiten conocer la historia del Ecuador.',
    imagen: 'assets/images/mitad_del_mundo.jpg',
    categoria: 'Cultura',
    favoritos: 35,
  ),
  SitioTuristico(
    id: '3',
    nombre: 'Baños de Agua Santa',
    ubicacion: 'Tungurahua, Ecuador',
    descripcion: 'Destino reconocido por sus cascadas, aguas termales y actividades de aventura. Entre sus atractivos destaca el Pailón del Diablo.',
    imagen: 'assets/images/banos.jpg',
    categoria: 'Aventura',
    favoritos: 52,
  ),
  SitioTuristico(
    id: '4',
    nombre: 'Islas Galápagos',
    ubicacion: 'Galápagos, Ecuador',
    descripcion: 'Archipiélago reconocido mundialmente por su biodiversidad, especies únicas y paisajes naturales de origen volcánico.',
    imagen: 'assets/images/galapagos.jpg',
    categoria: 'Naturaleza',
    favoritos: 85,
  ),
  SitioTuristico(
    id: '5',
    nombre: 'Volcán Cotopaxi',
    ubicacion: 'Cotopaxi, Ecuador',
    descripcion: 'Imponente volcán activo de los Andes ecuatorianos, rodeado de paisajes de páramo y espacios ideales para el turismo de montaña.',
    imagen: 'assets/images/cotopaxi.jpg',
    categoria: 'Aventura',
    favoritos: 61,
  ),
  SitioTuristico(
    id: '6',
    nombre: 'Laguna de Cuicocha',
    ubicacion: 'Imbabura, Ecuador',
    descripcion: 'Laguna ubicada en una caldera volcánica, conocida por sus islotes, senderos y hermosos paisajes naturales.',
    imagen: 'assets/images/cuicocha.jpg',
    categoria: 'Naturaleza',
    favoritos: 28,
  ),
  SitioTuristico(
    id: '7',
    nombre: 'Centro Histórico de Quito',
    ubicacion: 'Pichincha, Ecuador',
    descripcion: 'Patrimonio Cultural de la Humanidad reconocido por sus iglesias, plazas, museos y arquitectura colonial.',
    imagen: 'assets/images/quito.jpg',
    categoria: 'Cultura',
    favoritos: 73,
  ),
  SitioTuristico(
    id: '8',
    nombre: 'Mindo',
    ubicacion: 'Pichincha, Ecuador',
    descripcion: 'Destino rodeado de bosque nublado, ideal para observar aves, visitar cascadas y realizar actividades de aventura.',
    imagen: 'assets/images/mindo.jpg',
    categoria: 'Naturaleza',
    favoritos: 46,
  ),
  SitioTuristico(
    id: '9',
    nombre: 'Ruinas de Ingapirca',
    ubicacion: 'Cañar, Ecuador',
    descripcion: 'Complejo arqueológico que conserva importantes vestigios de las culturas cañari e inca del Ecuador.',
    imagen: 'assets/images/ingapirca.jpg',
    categoria: 'Cultura',
    favoritos: 32,
  ),
  SitioTuristico(
    id: '10',
    nombre: 'Volcán Chimborazo',
    ubicacion: 'Chimborazo, Ecuador',
    descripcion: 'La montaña más alta del Ecuador, reconocida por sus paisajes andinos, glaciares y presencia de vicuñas.',
    imagen: 'assets/images/chimborazo.jpg',
    categoria: 'Aventura',
    favoritos: 65,
  ),
];
const Map<String, Map<String, dynamic>> informacionDestinos = {
  '1': {
    'localidad': 'Quilotoa, cantón Pujilí',
    'actividades': [
      'Senderismo alrededor del cráter',
      'Fotografía de paisajes',
      'Descenso hacia la laguna',
    ],
    'recomendacion': 'Llevar ropa abrigada, agua y calzado adecuado.',
  },
  '2': {
    'localidad': 'San Antonio de Pichincha, Quito',
    'actividades': [
      'Visitar el monumento ecuatorial',
      'Recorrer los museos',
      'Conocer la cultura ecuatoriana',
    ],
    'recomendacion': 'Llevar protección solar y consultar los horarios.',
  },
  '3': {
    'localidad': 'Baños de Agua Santa',
    'actividades': [
      'Visitar el Pailón del Diablo',
      'Recorrer la ruta de las cascadas',
      'Disfrutar de las aguas termales',
    ],
    'recomendacion': 'Llevar ropa cómoda y protección para la lluvia.',
  },
  '4': {
    'localidad': 'Archipiélago de Galápagos',
    'actividades': [
      'Observación de fauna marina',
      'Visitar playas y senderos autorizados',
      'Conocer la biodiversidad',
    ],
    'recomendacion': 'Respetar las normas del Parque Nacional Galápagos.',
  },
  '5': {
    'localidad': 'Parque Nacional Cotopaxi',
    'actividades': [
      'Observación del volcán',
      'Recorrer senderos habilitados',
      'Fotografía de montaña',
    ],
    'recomendacion':
        'Consultar las condiciones de acceso y llevar ropa térmica.',
  },
  '6': {
    'localidad': 'Cantón Cotacachi',
    'actividades': [
      'Recorrer senderos autorizados',
      'Observar los islotes de la laguna',
      'Disfrutar de los paisajes andinos',
    ],
    'recomendacion': 'Llevar agua y calzado cómodo para caminar.',
  },
  '7': {
    'localidad': 'Centro Histórico, Quito',
    'actividades': [
      'Visitar iglesias históricas',
      'Recorrer la Plaza Grande',
      'Conocer museos y gastronomía',
    ],
    'recomendacion': 'Realizar recorridos diurnos y cuidar las pertenencias.',
  },
  '8': {
    'localidad': 'Mindo, cantón San Miguel de los Bancos',
    'actividades': [
      'Observación de aves',
      'Visitar cascadas',
      'Recorrer el bosque nublado',
    ],
    'recomendacion': 'Llevar repelente, impermeable y calzado adecuado.',
  },
  '9': {
    'localidad': 'Ingapirca, cantón Cañar',
    'actividades': [
      'Visitar el complejo arqueológico',
      'Conocer la historia cañari e inca',
      'Recorrer los senderos culturales',
    ],
    'recomendacion': 'Consultar los horarios y respetar las áreas protegidas.',
  },
  '10': {
    'localidad': 'Reserva de Producción de Fauna Chimborazo',
    'actividades': [
      'Observación de vicuñas',
      'Fotografía del volcán',
      'Visitar sectores habilitados',
    ],
    'recomendacion':
        'Aclimatarse a la altura y consultar las condiciones de acceso.',
  },
};
