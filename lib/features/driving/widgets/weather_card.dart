import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' show Position;

import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/features/driving/models/weather.dart';
import 'package:projet_flutter/features/driving/sensors/gps_service.dart';
import 'package:projet_flutter/features/driving/services/weather_service.dart';
import 'package:projet_flutter/features/driving/widgets/driving_ui.dart';

const _weekdays = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

/// Carte météo : conditions actuelles à la position du téléphone, conseil de
/// conduite et prévisions des 3 jours suivants (Open-Meteo).
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  final _gps = GpsService();
  final _service = WeatherService();
  Weather? _weather = WeatherService.lastResult;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _gpsMessage(GpsStatus status) => switch (status) {
    GpsStatus.serviceDisabled => 'Activez la localisation du téléphone.',
    GpsStatus.denied => 'Autorisez la localisation pour voir la météo.',
    GpsStatus.deniedForever =>
      'Localisation refusée : autorisez-la dans les réglages.',
    GpsStatus.ready => '',
  };

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    String? error;
    Weather? weather;
    try {
      final status = await _gps.ensureLocationAccess();
      if (status != GpsStatus.ready) {
        throw WeatherException(_gpsMessage(status));
      }
      final Position position;
      try {
        position = await _gps.currentPosition();
      } catch (_) {
        throw const WeatherException('Position indisponible pour le moment.');
      }
      weather = await _service.fetch(position.latitude, position.longitude);
    } on WeatherException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Impossible de charger la météo.';
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      _error = error;
      _weather = weather ?? _weather;
    });
  }

  @override
  Widget build(BuildContext context) {
    final weather = _weather;
    return SurfaceCard(
      child: AnimatedSize(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: weather == null
              ? _Placeholder(
                  key: ValueKey(_loading ? 'loading' : 'error'),
                  loading: _loading,
                  error: _error,
                  onRetry: _load,
                )
              : _Content(
                  key: const ValueKey('content'),
                  weather: weather,
                  loading: _loading,
                  error: _error,
                  onRefresh: _load,
                ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    super.key,
    required this.loading,
    required this.error,
    required this.onRetry,
  });

  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const IconTile(icon: Icons.wb_cloudy_rounded),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            loading
                ? 'Chargement de la météo…'
                : (error ?? 'Météo indisponible.'),
            style: TextStyle(
              color: loading ? AppColors.muted : AppColors.red,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
        if (!loading)
          TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    super.key,
    required this.weather,
    required this.loading,
    required this.error,
    required this.onRefresh,
  });

  final Weather weather;
  final bool loading;
  final String? error;
  final VoidCallback onRefresh;

  String _time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final info = weather.info;
    final warning = weather.isWarning;
    final next = weather.days.length > 1
        ? weather.days.sublist(1)
        : const <DayForecast>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconTile(icon: info.icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${weather.temperature.round()}° · ${info.label}',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Ressenti ${weather.feelsLike.round()}° · '
                    'vent ${weather.windKmh.round()} km/h',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    ),
                  )
                : IconButton(
                    tooltip: 'Actualiser',
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh_rounded),
                    color: AppColors.blue,
                  ),
          ],
        ),
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: warning
                ? AppColors.orange.withValues(alpha: 0.12)
                : AppColors.blueSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                warning
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline_rounded,
                size: 20,
                color: warning ? AppColors.orange : AppColors.blue,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  weather.advice,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (next.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              for (final day in next) Expanded(child: _DayColumn(day: day)),
            ],
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(
            '$error Dernière mise à jour à ${_time(weather.fetchedAt)}.',
            style: const TextStyle(
              color: AppColors.red,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ],
      ],
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({required this.day});

  final DayForecast day;

  @override
  Widget build(BuildContext context) {
    final info = describeWeather(day.code);
    return Column(
      children: [
        Text(
          _weekdays[day.date.weekday - 1],
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Icon(info.icon, color: AppColors.blue, size: 26),
        const SizedBox(height: 6),
        Text(
          '${day.max.round()}° / ${day.min.round()}°',
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (day.rainChance != null)
          Text(
            '${day.rainChance}% pluie',
            style: const TextStyle(color: AppColors.muted, fontSize: 11.5),
          ),
      ],
    );
  }
}
