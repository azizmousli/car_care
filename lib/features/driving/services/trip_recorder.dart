import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'package:projet_flutter/core/session/app_session.dart';
import 'package:projet_flutter/core/session/default_vehicle.dart';
import 'package:projet_flutter/features/driving/data/trip_repository.dart';
import 'package:projet_flutter/features/driving/models/trip.dart';
import 'package:projet_flutter/features/driving/sensors/gps_service.dart';
import 'package:projet_flutter/features/driving/sensors/gyroscope_service.dart';
import 'package:projet_flutter/features/driving/services/driving_config.dart';
import 'package:projet_flutter/features/driving/services/driving_score.dart';

enum RecorderState { off, watching, recording }

/// Enregistre les trajets, y compris en arrière-plan.
///
/// * Mode automatique : surveille la vitesse, démarre un trajet quand on roule
///   et le termine après [DrivingConfig.stopIdle] d'arrêt continu.
/// * Mode manuel : boutons Démarrer / Terminer.
///
/// C'est un singleton qui vit tant que l'application est en mémoire : il
/// continue à tourner quand on quitte l'écran ou qu'on réduit l'appli.
class TripRecorder extends ChangeNotifier {
  TripRecorder._();

  static final TripRecorder instance = TripRecorder._();

  final GpsService _gps = GpsService();
  final GyroscopeService _gyroscope = GyroscopeService();
  final TripRepository _repository = TripRepository();

  /// Incrémenté à chaque création / modification / suppression automatique,
  /// pour que la liste des trajets se recharge.
  final ValueNotifier<int> tripsVersion = ValueNotifier<int>(0);

  RecorderState _state = RecorderState.off;
  bool _autoMode = false;
  String? _error;
  GpsStatus? _blockedBy;

  StreamSubscription<Position>? _subscription;
  Timer? _ticker;
  int _ticks = 0;
  bool _finishing = false;

  // Détection du départ
  Position? _lastPosition;
  DateTime? _movingSince;
  double _pendingMeters = 0;

  // Trajet en cours
  bool _manual = false;
  int? _tripId;
  int? _vehicleId;
  DateTime? _startedAt;
  DateTime? _lastMovingAt;
  double _distanceMeters = 0;
  double _maxSpeedKmh = 0;
  double _currentSpeedKmh = 0;
  DrivingScoreTracker? _score;
  StreamSubscription<double>? _gyroSubscription;

  RecorderState get state => _state;
  bool get autoMode => _autoMode;
  bool get isRecording => _state == RecorderState.recording;
  String? get error => _error;
  GpsStatus? get blockedBy => _blockedBy;
  double get distanceKm => _distanceMeters / 1000;
  double get currentSpeedKmh => _currentSpeedKmh;
  double get maxSpeedKmh => _maxSpeedKmh;

  /// Score de conduite du trajet en cours (null hors enregistrement).
  int? get liveScore =>
      _score?.score(distanceKm: distanceKm, duration: _movingDuration());
  Duration get elapsed => _startedAt == null
      ? Duration.zero
      : DateTime.now().difference(_startedAt!);

  Future<void> openSettings() async {
    if (_blockedBy == GpsStatus.serviceDisabled) {
      await _gps.openLocationSettings();
    } else {
      await _gps.openAppSettings();
    }
  }

  // ---------------------------------------------------------------- commandes

  Future<void> setAutoMode(bool value) async {
    if (value == _autoMode) {
      return;
    }
    if (value) {
      if (!await _prepare()) {
        notifyListeners();
        return;
      }
      _autoMode = true;
      if (_state == RecorderState.off) {
        _state = RecorderState.watching;
      }
      _openStream();
    } else {
      _autoMode = false;
      if (_state == RecorderState.watching) {
        await _closeStream();
        _state = RecorderState.off;
      }
    }
    notifyListeners();
  }

  Future<void> startManual() async {
    if (isRecording) {
      return;
    }
    if (!await _prepare()) {
      notifyListeners();
      return;
    }
    _openStream();
    await _beginTrip(manual: true, startedAt: DateTime.now(), meters: 0);
  }

  Future<void> stopManual() async {
    if (isRecording) {
      await _finishTrip();
    }
  }

  // ------------------------------------------------------------------ interne

  Future<bool> _prepare() async {
    _error = null;
    _blockedBy = null;
    await DefaultVehicle.ensure();
    if (AppSession.currentVehicleId.value == null) {
      _error = 'Sélectionnez d’abord un véhicule.';
      return false;
    }
    final status = await _gps.ensureReady();
    if (status == GpsStatus.ready) {
      return true;
    }
    _blockedBy = status;
    _error = switch (status) {
      GpsStatus.serviceDisabled => 'Activez la localisation du téléphone.',
      GpsStatus.denied => 'La permission de localisation est nécessaire.',
      GpsStatus.deniedForever =>
        'Permission refusée : autorisez la localisation dans les réglages.',
      GpsStatus.ready => null,
    };
    return false;
  }

  void _openStream() {
    _subscription ??= _gps.positions().listen(
      _onPosition,
      onError: (Object _) => _onStreamError(),
    );
  }

  Future<void> _closeStream() async {
    await _subscription?.cancel();
    _subscription = null;
    _lastPosition = null;
    _movingSince = null;
    _pendingMeters = 0;
  }

  void _onStreamError() {
    _error = 'La localisation a été interrompue.';
    _autoMode = false;
    if (isRecording) {
      unawaited(_finishTrip());
    } else {
      unawaited(_closeStream());
      _state = RecorderState.off;
    }
    notifyListeners();
  }

  void _onPosition(Position p) {
    if (p.accuracy > DrivingConfig.maxAccuracyMeters) {
      return;
    }
    var speedKmh = math.max(0.0, p.speed) * 3.6;
    if (speedKmh > DrivingConfig.maxPlausibleSpeedKmh) {
      speedKmh = _currentSpeedKmh;
    }
    _currentSpeedKmh = speedKmh;
    final now = DateTime.now();
    final previous = _lastPosition;
    final step = previous == null
        ? 0.0
        : Geolocator.distanceBetween(
            previous.latitude,
            previous.longitude,
            p.latitude,
            p.longitude,
          );

    if (_state == RecorderState.watching) {
      _detectStart(speedKmh, now, step);
    } else if (_state == RecorderState.recording) {
      if (speedKmh >= DrivingConfig.stopSpeedKmh) {
        _distanceMeters += step;
        _lastMovingAt = now;
      }
      if (speedKmh > _maxSpeedKmh) {
        _maxSpeedKmh = speedKmh;
      }
      _score?.onSpeed(speedKmh, now);
    }
    _lastPosition = p;
    notifyListeners();
  }

  void _detectStart(double speedKmh, DateTime now, double step) {
    if (speedKmh < DrivingConfig.startSpeedKmh) {
      _movingSince = null;
      _pendingMeters = 0;
      return;
    }
    _movingSince ??= now;
    _pendingMeters += step;
    if (now.difference(_movingSince!) >= DrivingConfig.startConfirm) {
      unawaited(
        _beginTrip(
          manual: false,
          startedAt: _movingSince!,
          meters: _pendingMeters,
        ),
      );
    }
  }

  Future<void> _beginTrip({
    required bool manual,
    required DateTime startedAt,
    required double meters,
  }) async {
    if (isRecording) {
      return;
    }
    final vehicleId = AppSession.currentVehicleId.value;
    if (vehicleId == null) {
      _error = 'Sélectionnez d’abord un véhicule.';
      notifyListeners();
      return;
    }
    // Passe tout de suite en « enregistrement » pour ne pas démarrer deux fois.
    _state = RecorderState.recording;
    _manual = manual;
    _vehicleId = vehicleId;
    _startedAt = startedAt;
    _lastMovingAt = DateTime.now();
    _distanceMeters = meters;
    _maxSpeedKmh = _currentSpeedKmh;
    _movingSince = null;
    _pendingMeters = 0;
    _ticks = 0;
    _error = null;
    _startScoring();
    try {
      _tripId = await _repository.create(_snapshot());
      tripsVersion.value++;
    } catch (_) {
      _error = 'Impossible d’enregistrer le trajet.';
    }
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    notifyListeners();
  }

  Duration _movingDuration() {
    final start = _startedAt;
    if (start == null) {
      return Duration.zero;
    }
    final end = _lastMovingAt ?? DateTime.now();
    return end.difference(start);
  }

  void _startScoring() {
    _score = DrivingScoreTracker();
    _gyroSubscription?.cancel();
    _gyroSubscription = _gyroscope.angularSpeed().listen(
      (value) => _score?.onGyro(value, DateTime.now()),
      // Pas de gyroscope sur ce téléphone : le score se base sur le GPS seul.
      onError: (Object _) {},
    );
  }

  Future<void> _stopScoring() async {
    await _gyroSubscription?.cancel();
    _gyroSubscription = null;
    _score = null;
  }

  Trip _snapshot() {
    final seconds = math.max(1, _movingDuration().inSeconds);
    final km = _distanceMeters / 1000;
    return Trip(
      id: _tripId,
      vehicleId: _vehicleId!,
      startDate: _startedAt!,
      distance: double.parse(km.toStringAsFixed(2)),
      duration: seconds,
      maxSpeed: _maxSpeedKmh == 0 ? null : _maxSpeedKmh.roundToDouble(),
      drivingScore: _score?.score(
        distanceKm: km,
        duration: Duration(seconds: seconds),
      ),
    );
  }

  void _onTick() {
    if (!isRecording) {
      return;
    }
    _ticks++;
    final idle = DateTime.now().difference(_lastMovingAt ?? DateTime.now());
    if (idle >= DrivingConfig.stopIdle) {
      unawaited(_finishTrip());
      return;
    }
    if (_ticks % DrivingConfig.saveInterval.inSeconds == 0) {
      unawaited(_saveProgress());
    }
    notifyListeners();
  }

  Future<void> _saveProgress() async {
    if (_tripId == null) {
      return;
    }
    try {
      await _repository.update(_snapshot());
    } catch (_) {
      // On réessaiera au prochain enregistrement.
    }
  }

  Future<void> _finishTrip() async {
    if (_finishing || !isRecording) {
      return;
    }
    _finishing = true;
    _ticker?.cancel();
    _ticker = null;
    try {
      final id = _tripId;
      if (id != null) {
        final tooShort = !_manual && distanceKm < DrivingConfig.minAutoTripKm;
        if (tooShort) {
          await _repository.delete(id);
        } else {
          await _repository.update(_snapshot());
        }
        tripsVersion.value++;
      }
    } catch (_) {
      _error = 'Impossible d’enregistrer le trajet.';
    } finally {
      await _stopScoring();
      _tripId = null;
      _startedAt = null;
      _lastMovingAt = null;
      _distanceMeters = 0;
      _maxSpeedKmh = 0;
      _finishing = false;
    }
    if (_autoMode) {
      _state = RecorderState.watching;
    } else {
      _state = RecorderState.off;
      await _closeStream();
    }
    notifyListeners();
  }
}
