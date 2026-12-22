import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:projet_flutter/core/theme/app_colors.dart';
import 'package:projet_flutter/features/driving/data/trip_repository.dart';
import 'package:projet_flutter/features/driving/models/trip.dart';
import 'package:projet_flutter/features/driving/widgets/driving_ui.dart';
import 'package:projet_flutter/features/driving/widgets/trip_formatters.dart';

/// Formulaire d'ajout (Create) ou de modification (Update) d'un trajet.
/// Se ferme avec `true` quand le trajet a été enregistré.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, required this.vehicleId, this.trip});

  final int vehicleId;

  /// Trajet à modifier ; null pour en créer un nouveau.
  final Trip? trip;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repository = TripRepository();
  late final TextEditingController _dateController;
  late final TextEditingController _distanceController;
  late final TextEditingController _minutesController;
  late final TextEditingController _maxSpeedController;
  late final TextEditingController _scoreController;
  late DateTime _startDate;
  bool _saving = false;

  bool get _isEditing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _startDate = trip?.startDate ?? DateTime.now();
    _dateController = TextEditingController(text: formatTripDate(_startDate));
    _distanceController = TextEditingController(
      text: trip == null ? '' : trip.distance.toString(),
    );
    _minutesController = TextEditingController(
      text: trip == null ? '' : (trip.duration / 60).round().toString(),
    );
    _maxSpeedController = TextEditingController(
      text: trip?.maxSpeed == null ? '' : trip!.maxSpeed.toString(),
    );
    _scoreController = TextEditingController(
      text: trip?.drivingScore == null ? '' : trip!.drivingScore.toString(),
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    _distanceController.dispose();
    _minutesController.dispose();
    _maxSpeedController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  double? _parseDouble(String? value) =>
      double.tryParse((value ?? '').trim().replaceAll(',', '.'));

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startDate),
    );
    if (time == null || !mounted) {
      return;
    }
    setState(() {
      _startDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _dateController.text = formatTripDate(_startDate);
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) {
      return;
    }
    setState(() => _saving = true);
    final maxSpeedText = _maxSpeedController.text.trim();
    final scoreText = _scoreController.text.trim();
    final trip = Trip(
      id: widget.trip?.id,
      vehicleId: widget.vehicleId,
      startDate: _startDate,
      distance: _parseDouble(_distanceController.text)!,
      duration: int.parse(_minutesController.text.trim()) * 60,
      maxSpeed: maxSpeedText.isEmpty ? null : _parseDouble(maxSpeedText),
      drivingScore: scoreText.isEmpty ? null : int.parse(scoreText),
    );
    try {
      if (_isEditing) {
        await _repository.update(trip);
      } else {
        await _repository.create(trip);
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’enregistrer le trajet.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const decimalKeyboard = TextInputType.numberWithOptions(decimal: true);
    final decimalFormatter = FilteringTextInputFormatter.allow(
      RegExp(r'[0-9.,]'),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            DrivingHeader(
              title: _isEditing ? 'Modifier le trajet' : 'Nouveau trajet',
              subtitle: 'Renseignez les informations du déplacement',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: SurfaceCard(
                  radius: 28,
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _dateController,
                          readOnly: true,
                          onTap: _pickDate,
                          style: drivingFieldTextStyle,
                          decoration: drivingInputDecoration(
                            label: 'Date et heure de départ',
                            icon: Icons.calendar_month_rounded,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _distanceController,
                          keyboardType: decimalKeyboard,
                          inputFormatters: [decimalFormatter],
                          textInputAction: TextInputAction.next,
                          style: drivingFieldTextStyle,
                          decoration: drivingInputDecoration(
                            label: 'Distance (km)',
                            hint: 'ex. 12,5',
                            icon: Icons.route_rounded,
                          ),
                          validator: (value) {
                            final distance = _parseDouble(value);
                            if (distance == null || distance < 0) {
                              return 'Entrez une distance valide.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _minutesController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.next,
                          style: drivingFieldTextStyle,
                          decoration: drivingInputDecoration(
                            label: 'Durée (minutes)',
                            hint: 'ex. 25',
                            icon: Icons.timer_outlined,
                          ),
                          validator: (value) {
                            final minutes = int.tryParse((value ?? '').trim());
                            if (minutes == null || minutes < 1) {
                              return 'Entrez une durée en minutes.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _maxSpeedController,
                          keyboardType: decimalKeyboard,
                          inputFormatters: [decimalFormatter],
                          textInputAction: TextInputAction.next,
                          style: drivingFieldTextStyle,
                          decoration: drivingInputDecoration(
                            label: 'Vitesse maximale (km/h) — facultatif',
                            icon: Icons.speed_rounded,
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return null;
                            }
                            final speed = _parseDouble(value);
                            if (speed == null || speed < 0) {
                              return 'Vitesse invalide.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _scoreController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: drivingFieldTextStyle,
                          decoration: drivingInputDecoration(
                            label: 'Score de conduite (0-100) — facultatif',
                            icon: Icons.emoji_events_outlined,
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return null;
                            }
                            final score = int.tryParse(value!.trim());
                            if (score == null || score > 100) {
                              return 'Entrez un score entre 0 et 100.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 22),
                        PrimaryActionButton(
                          label: _saving ? 'Enregistrement…' : 'Enregistrer',
                          icon: Icons.check_rounded,
                          onPressed: _saving ? null : _save,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
