/// Filtros del listado: rango de fechas, categoría y lugar.
class Filtros {
  final DateTime? desde;
  final DateTime? hasta;
  final String? categoria;
  final String lugar;

  const Filtros({this.desde, this.hasta, this.categoria, this.lugar = ''});

  bool get hayActivos =>
      desde != null || hasta != null || categoria != null || lugar.trim().isNotEmpty;
}
