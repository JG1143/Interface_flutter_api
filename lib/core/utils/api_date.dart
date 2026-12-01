const _monthNumbers = {
  'enero': 1,
  'ene': 1,
  'january': 1,
  'jan': 1,
  'febrero': 2,
  'feb': 2,
  'february': 2,
  'marzo': 3,
  'mar': 3,
  'march': 3,
  'abril': 4,
  'abr': 4,
  'april': 4,
  'apr': 4,
  'mayo': 5,
  'may': 5,
  'junio': 6,
  'jun': 6,
  'june': 6,
  'julio': 7,
  'jul': 7,
  'july': 7,
  'agosto': 8,
  'ago': 8,
  'august': 8,
  'aug': 8,
  'septiembre': 9,
  'setiembre': 9,
  'sep': 9,
  'sept': 9,
  'september': 9,
  'octubre': 10,
  'oct': 10,
  'october': 10,
  'noviembre': 11,
  'nov': 11,
  'november': 11,
  'diciembre': 12,
  'dic': 12,
  'dec': 12,
  'december': 12,
};

const _spanishWeekdays = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

const _spanishMonths = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

DateTime? _makeCalendarDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;

  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

DateTime? _parseApiDate(String text) {
  final isoDate = DateTime.tryParse(text);
  if (isoDate != null) {
    return _makeCalendarDate(isoDate.year, isoDate.month, isoDate.day);
  }

  final numericMatch = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$')
      .firstMatch(text);
  if (numericMatch != null) {
    return _makeCalendarDate(
      int.parse(numericMatch.group(3)!),
      int.parse(numericMatch.group(2)!),
      int.parse(numericMatch.group(1)!),
    );
  }

  final textMatch = RegExp(
    r'^(?:[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+,\s+)?'
    r'(\d{1,2})\s+(?:de\s+)?'
    r'([A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+)\.?\s+(?:de\s+)?(\d{4})',
  ).firstMatch(text);
  if (textMatch == null) return null;

  final month = _monthNumbers[textMatch.group(2)!.toLowerCase()];
  if (month == null) return null;

  return _makeCalendarDate(
    int.parse(textMatch.group(3)!),
    month,
    int.parse(textMatch.group(1)!),
  );
}

String apiDateToInput(dynamic value) {
  final text = value.toString().trim();
  final date = _parseApiDate(text);
  if (date == null) return text;

  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

String formatDateInSpanish(String value) {
  final date = _parseApiDate(value.trim());
  if (date == null) return value;

  return '${_spanishWeekdays[date.weekday - 1]}, ${date.day} de '
      '${_spanishMonths[date.month - 1]} de ${date.year}';
}
