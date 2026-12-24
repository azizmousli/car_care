import 'dart:math';

class VibrationResult {
  const VibrationResult({required this.average, required this.peak});

  final double average;
  final double peak;
}

double magnitude(double x, double y, double z) => sqrt(x * x + y * y + z * z);

/// Calcule la moyenne et le pic des ecarts par rapport a la valeur moyenne
/// (ce qui retire la gravite). Retourne null s'il y a trop peu de mesures.
VibrationResult? computeVibration(List<double> magnitudes) {
  if (magnitudes.length < 5) return null;
  final mean = magnitudes.reduce((a, b) => a + b) / magnitudes.length;
  double sum = 0;
  double peak = 0;
  for (final m in magnitudes) {
    final d = (m - mean).abs();
    sum += d;
    if (d > peak) peak = d;
  }
  return VibrationResult(average: sum / magnitudes.length, peak: peak);
}
