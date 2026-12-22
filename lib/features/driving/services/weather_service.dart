import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:projet_flutter/features/driving/models/weather.dart';

class WeatherException implements Exception {
  const WeatherException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Appelle l'API Open-Meteo (gratuite, sans clé).
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Dernier résultat obtenu, gardé en mémoire pour l'afficher hors connexion.
  static Weather? lastResult;

  Future<Weather> fetch(double latitude, double longitude) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toStringAsFixed(4),
      'longitude': longitude.toStringAsFixed(4),
      'current':
          'temperature_2m,apparent_temperature,weather_code,'
          'wind_speed_10m,precipitation',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max',
      'timezone': 'auto',
      'forecast_days': '4',
    });
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw const WeatherException('Le service météo est indisponible.');
      }
      final weather = Weather.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      lastResult = weather;
      return weather;
    } on WeatherException {
      rethrow;
    } on TimeoutException {
      throw const WeatherException('Le service météo ne répond pas.');
    } on SocketException {
      throw const WeatherException('Pas de connexion internet.');
    } on http.ClientException {
      throw const WeatherException('Pas de connexion internet.');
    } on FormatException {
      throw const WeatherException('Réponse météo invalide.');
    } on TypeError {
      throw const WeatherException('Réponse météo invalide.');
    }
  }
}
