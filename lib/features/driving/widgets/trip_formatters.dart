/// Mise en forme des valeurs d'un trajet (sans dépendance externe).

String _two(int value) => value.toString().padLeft(2, '0');

/// `21/12/2026 à 14:05`
String formatTripDate(DateTime date) =>
    '${_two(date.day)}/${_two(date.month)}/${date.year} à '
    '${_two(date.hour)}:${_two(date.minute)}';

/// `12,5 km`
String formatDistance(double km) =>
    '${km.toStringAsFixed(1).replaceAll('.', ',')} km';

/// `45 s`, `25 min` ou `1 h 05`
String formatDuration(int seconds) {
  if (seconds < 60) {
    return '$seconds s';
  }
  final minutes = (seconds / 60).round();
  if (minutes < 60) {
    return '$minutes min';
  }
  return '${minutes ~/ 60} h ${_two(minutes % 60)}';
}

/// Chronomètre : `07:42` ou `1:05:09`
String formatClock(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;
  return hours > 0
      ? '$hours:${_two(minutes)}:${_two(seconds)}'
      : '${_two(minutes)}:${_two(seconds)}';
}
