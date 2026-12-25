import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:projet_flutter/core/session/app_session.dart';
import 'package:projet_flutter/core/session/default_vehicle.dart';
import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/features/driving/data/trip_repository.dart';
import 'package:projet_flutter/features/driving/models/trip.dart';
import 'package:projet_flutter/features/driving/screens/trip_form_screen.dart';
import 'package:projet_flutter/features/driving/services/trip_recorder.dart';
import 'package:projet_flutter/features/driving/widgets/auto_mode_card.dart';
import 'package:projet_flutter/features/driving/widgets/driving_ui.dart';
import 'package:projet_flutter/features/driving/widgets/recording_card.dart';
import 'package:projet_flutter/features/driving/widgets/trip_formatters.dart';
import 'package:projet_flutter/features/driving/widgets/trip_tile.dart';
import 'package:projet_flutter/features/driving/widgets/weather_card.dart';

/// Écran d'entrée du module « Conduite et météo » (Tâche 6) :
/// détection automatique, trajet en cours, et historique des trajets
/// (Read) avec ajout manuel (Create), modification (Update) et
/// suppression (Delete).
class DrivingHomeScreen extends StatefulWidget {
  const DrivingHomeScreen({super.key});

  static const routeName = '/conduite';

  @override
  State<DrivingHomeScreen> createState() => _DrivingHomeScreenState();
}

class _DrivingHomeScreenState extends State<DrivingHomeScreen> {
  final _repository = TripRepository();
  final _recorder = TripRecorder.instance;
  late Future<List<Trip>> _trips;

  @override
  void initState() {
    super.initState();
    _trips = _load();
    AppSession.currentVehicleId.addListener(_reload);
    _recorder.tripsVersion.addListener(_reload);
  }

  @override
  void dispose() {
    AppSession.currentVehicleId.removeListener(_reload);
    _recorder.tripsVersion.removeListener(_reload);
    super.dispose();
  }

  Future<List<Trip>> _load() async {
    await DefaultVehicle.ensure();
    final vehicleId = AppSession.currentVehicleId.value;
    if (vehicleId == null) {
      return const [];
    }
    return _repository.getAll(vehicleId);
  }

  void _reload() {
    if (!mounted) {
      return;
    }
    setState(() {
      _trips = _load();
    });
  }

  Future<void> _openForm([Trip? trip]) async {
    final vehicleId = AppSession.currentVehicleId.value;
    if (vehicleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sélectionnez d’abord un véhicule.')),
      );
      return;
    }
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => TripFormScreen(vehicleId: vehicleId, trip: trip),
      ),
    );
    if (saved == true) {
      _reload();
    }
  }

  Future<void> _confirmDelete(Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Supprimer ce trajet ?',
          style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800),
        ),
        content: Text('Trajet du ${formatTripDate(trip.startDate)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await _repository.delete(trip.id!);
    _reload();
  }

  Widget _message(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.muted, fontSize: 14, height: 1.4),
    ),
  );

  Widget _history() {
    return FutureBuilder<List<Trip>>(
      future: _trips,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return _message('Impossible de charger les trajets.');
        }
        if (AppSession.currentVehicleId.value == null) {
          return _message('Sélectionnez d’abord un véhicule.');
        }
        final trips = snapshot.data ?? const <Trip>[];
        if (trips.isEmpty) {
          return _message(
            'Aucun trajet pour le moment.\n'
            'Activez la détection automatique ou ajoutez-en un.',
          );
        }
        return Column(
          children: [
            for (final trip in trips)
              TripTile(
                key: ValueKey(trip.id),
                trip: trip,
                onTap: () => _openForm(trip),
                onDelete: () => _confirmDelete(trip),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openForm,
          backgroundColor: AppColors.blue,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Ajouter un trajet',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: Column(
          children: [
            const DrivingHeader(
              title: 'Conduite et météo',
              subtitle: 'Vos trajets, enregistrés même en arrière-plan',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                children: [
                  ListenableBuilder(
                    listenable: _recorder,
                    builder: (context, _) => Column(
                      children: [
                        AutoModeCard(recorder: _recorder),
                        const SizedBox(height: 14),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 380),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeOut,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: SizeTransition(
                                  sizeFactor: animation,
                                  axisAlignment: -1,
                                  child: child,
                                ),
                              ),
                          child: _recorder.isRecording
                              ? RecordingCard(
                                  key: const ValueKey('recording'),
                                  recorder: _recorder,
                                )
                              : PrimaryActionButton(
                                  key: const ValueKey('start'),
                                  label: 'Démarrer un trajet',
                                  icon: Icons.play_arrow_rounded,
                                  onPressed: _recorder.startManual,
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const WeatherCard(),
                  const SizedBox(height: 26),
                  const Text(
                    'Historique',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _history(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
