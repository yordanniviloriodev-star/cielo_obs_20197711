/// Utilidades para mostrar fechas y duraciones en español sin librerías extra.

const _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

/// Agrega un cero a la izquierda: 7 -> "07".
String dosDigitos(int n) => n.toString().padLeft(2, '0');

String formatearFecha(DateTime d) => '${d.day} ${_meses[d.month - 1]} ${d.year}';

String formatearHora(DateTime d) => '${dosDigitos(d.hour)}:${dosDigitos(d.minute)}';

String formatearFechaHora(DateTime d) => '${formatearFecha(d)} · ${formatearHora(d)}';

/// 45 -> "45 s", 120 -> "2 min", 150 -> "2 min 30 s".
String formatearDuracion(int? segundos) {
  if (segundos == null) return '—';
  if (segundos < 60) return '$segundos s';
  final min = segundos ~/ 60;
  final seg = segundos % 60;
  return seg == 0 ? '$min min' : '$min min $seg s';
}
