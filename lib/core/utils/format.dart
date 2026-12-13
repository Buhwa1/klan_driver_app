String titleCase(String key) => key
    .split('_')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');

String _number(double v) =>
    v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');

String _thousands(num v) => v.round().toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');

/// The API sends percentages as fractions (0.86 is 86%).
String formatMeasure(double? value, String unit) {
  if (value == null) return 'N/A';
  switch (unit) {
    case 'percent':
      return '${_number(value * 100)}%';
    case 'ugx':
      return 'UGX ${_thousands(value)}';
    case 'km_per_litre':
      return '${_number(value)} km/L';
    case 'km_per_hour':
      return '${_number(value)} km/h';
    case 'hour_of_day':
      final minutes = (value * 60).round();
      final h = (minutes ~/ 60).toString().padLeft(2, '0');
      final m = (minutes % 60).toString().padLeft(2, '0');
      return '$h:$m';
    default:
      return unit.isEmpty ? _number(value) : '${_number(value)} $unit';
  }
}

String? targetStatus(double? value, double? target, String direction) {
  if (value == null || target == null) return null;
  final met = direction == 'lower_is_better' ? value <= target : value >= target;
  return met ? 'On target' : 'Off target';
}

/// Kampala is UTC+3 all year.
String formatKampala(DateTime time) =>
    time.toUtc().add(const Duration(hours: 3)).toString().substring(0, 16);

String formatField(String key, Object? value) {
  if (value == null) return 'N/A';
  if (value is bool) return value ? 'Yes' : 'No';
  if (key == 'earned_ugx' && value is num) {
    return formatMeasure(value.toDouble(), 'ugx');
  }
  if (value is String) {
    if (key.endsWith('_at')) {
      final time = DateTime.tryParse(value);
      if (time != null) return formatKampala(time);
    }
    if (RegExp(r'^[a-z_]+$').hasMatch(value)) return titleCase(value);
  }
  return value.toString();
}
