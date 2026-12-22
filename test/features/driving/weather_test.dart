import 'package:flutter_test/flutter_test.dart';

import 'package:projet_flutter/features/driving/models/weather.dart';

const _sample = {
  'current': {
    'time': '2026-12-23T09:00',
    'temperature_2m': 17.4,
    'apparent_temperature': 15.9,
    'weather_code': 61,
    'wind_speed_10m': 22.3,
    'precipitation': 1.2,
  },
  'daily': {
    'time': ['2026-12-23', '2026-12-24', '2026-12-25', '2026-12-26'],
    'weather_code': [61, 3, 0, 95],
    'temperature_2m_max': [18.0, 19.5, 21.0, 17.0],
    'temperature_2m_min': [11.0, 12.5, 13.0, 12.0],
    'precipitation_probability_max': [80, 20, 0, 70],
  },
};

void main() {
  test('lecture de la réponse Open-Meteo', () {
    final weather = Weather.fromJson(_sample);
    expect(weather.temperature, 17.4);
    expect(weather.feelsLike, 15.9);
    expect(weather.code, 61);
    expect(weather.windKmh, 22.3);
    expect(weather.days.length, 4);
    expect(weather.days[1].max, 19.5);
    expect(weather.days[3].rainChance, 70);
  });

  test('libellés des codes météo', () {
    expect(describeWeather(0).label, 'Ciel dégagé');
    expect(describeWeather(61).label, 'Pluie');
    expect(describeWeather(45).label, 'Brouillard');
    expect(describeWeather(95).label, 'Orage');
  });

  test('conseil de conduite', () {
    final rain = Weather.fromJson(_sample);
    expect(rain.advice, startsWith('Pluie'));
    expect(rain.isWarning, isTrue);

    final clear = Weather.fromJson({
      ..._sample,
      'current': {
        ...(_sample['current']! as Map<String, Object>),
        'weather_code': 0,
        'precipitation': 0.0,
      },
    });
    expect(clear.advice, 'Bonnes conditions de conduite.');
    expect(clear.isWarning, isFalse);
  });
}
