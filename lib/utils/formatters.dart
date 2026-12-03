import 'package:intl/intl.dart';

/// Texto mostrado cuando un valor de la API no es utilizable.
const String kPlaceholder = '-';

/// Guarda compartida para todo texto que viene de la API:
/// cubre `null`, el texto literal "null" y la cadena vacía.
extension DisplayText on String? {
  bool get isUsable {
    final value = this?.trim();
    return value != null && value.isNotEmpty && value.toLowerCase() != 'null';
  }

  String orPlaceholder([String placeholder = kPlaceholder]) =>
      isUsable ? this!.trim() : placeholder;
}

final NumberFormat _numberFormat = NumberFormat.decimalPattern('es');

/// Formatea cantidades según la configuración regional española (1.234).
String formatCount(num value) => _numberFormat.format(value);

/// Convierte la fecha de emisión de la API ("December 2, 2013")
/// a formato español ("2 de diciembre de 2013").
String formatAirDate(String? raw) {
  if (!raw.isUsable) return kPlaceholder;
  try {
    final date = DateFormat('MMMM d, yyyy', 'en_US').parseStrict(raw!.trim());
    return DateFormat.yMMMMd('es').format(date);
  } catch (_) {
    return raw!.trim();
  }
}

/// "S01E05" → "T1 · E5"
String formatEpisodeCode(String? code) {
  if (!code.isUsable) return kPlaceholder;
  final match = RegExp(r'^S(\d+)E(\d+)$').firstMatch(code!.trim());
  if (match == null) return code.trim();
  return 'T${int.parse(match.group(1)!)} · E${int.parse(match.group(2)!)}';
}
