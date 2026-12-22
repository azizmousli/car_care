import 'package:flutter/material.dart';

/// Libellé et icône associés à un code météo WMO (utilisé par Open-Meteo).
class WeatherInfo {
  const WeatherInfo(this.label, this.icon);

  final String label;
  final IconData icon;
}

WeatherInfo describeWeather(int code) {
  if (code == 0) {
    return const WeatherInfo('Ciel dégagé', Icons.wb_sunny_rounded);
  }
  if (code <= 2) {
    return const WeatherInfo('Peu nuageux', Icons.wb_cloudy_rounded);
  }
  if (code == 3) {
    return const WeatherInfo('Couvert', Icons.cloud_rounded);
  }
  if (code == 45 || code == 48) {
    return const WeatherInfo('Brouillard', Icons.foggy);
  }
  if (code >= 51 && code <= 57) {
    return const WeatherInfo('Bruine', Icons.grain_rounded);
  }
  if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) {
    return const WeatherInfo('Pluie', Icons.water_drop_rounded);
  }
  if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
    return const WeatherInfo('Neige', Icons.ac_unit_rounded);
  }
  if (code >= 95) {
    return const WeatherInfo('Orage', Icons.thunderstorm_rounded);
  }
  return const WeatherInfo('Variable', Icons.cloud_queue_rounded);
}

class DayForecast {
  const DayForecast({
    required this.date,
    required this.code,
    required this.max,
    required this.min,
    this.rainChance,
  });

  final DateTime date;
  final int code;
  final double max;
  final double min;

  /// Probabilité de précipitations en % (peut être absente).
  final int? rainChance;
}

/// Météo actuelle + prévisions des jours suivants (réponse d'Open-Meteo).
class Weather {
  const Weather({
    required this.temperature,
    required this.feelsLike,
    required this.code,
    required this.windKmh,
    required this.precipitation,
    required this.days,
    required this.fetchedAt,
  });

  final double temperature;
  final double feelsLike;
  final int code;
  final double windKmh;
  final double precipitation;
  final List<DayForecast> days;
  final DateTime fetchedAt;

  factory Weather.fromJson(Map<String, dynamic> json, {DateTime? now}) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    final times = (daily['time'] as List).cast<String>();
    final codes = daily['weather_code'] as List;
    final maxes = daily['temperature_2m_max'] as List;
    final mins = daily['temperature_2m_min'] as List;
    final rain = daily['precipitation_probability_max'] as List?;
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      code: (current['weather_code'] as num).toInt(),
      windKmh: (current['wind_speed_10m'] as num).toDouble(),
      precipitation: (current['precipitation'] as num?)?.toDouble() ?? 0,
      days: [
        for (var i = 0; i < times.length; i++)
          DayForecast(
            date: DateTime.parse(times[i]),
            code: (codes[i] as num).toInt(),
            max: (maxes[i] as num).toDouble(),
            min: (mins[i] as num).toDouble(),
            rainChance: rain == null ? null : (rain[i] as num?)?.toInt(),
          ),
      ],
      fetchedAt: now ?? DateTime.now(),
    );
  }

  WeatherInfo get info => describeWeather(code);

  /// Conseil de conduite selon les conditions actuelles.
  String get advice {
    if (code >= 95) {
      return 'Orage : évitez de rouler si possible.';
    }
    if (code == 45 || code == 48) {
      return 'Brouillard : réduisez votre vitesse et allumez vos feux.';
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return 'Neige : conduite très prudente.';
    }
    final rainy =
        (code >= 51 && code <= 67) ||
        (code >= 80 && code <= 82) ||
        precipitation > 0.5;
    if (rainy) {
      return 'Pluie : chaussée glissante, gardez vos distances.';
    }
    if (windKmh >= 50) {
      return 'Vent fort : attention aux rafales.';
    }
    if (temperature <= 3) {
      return 'Risque de verglas : soyez prudent.';
    }
    return 'Bonnes conditions de conduite.';
  }

  /// `true` si le conseil signale un danger (affiché en orange).
  bool get isWarning => advice != 'Bonnes conditions de conduite.';
}
