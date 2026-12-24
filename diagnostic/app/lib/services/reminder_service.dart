import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../data/db_helper.dart';
import '../models/diagnostic.dart';

class ReminderService {
  static final ReminderService instance = ReminderService._();
  ReminderService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'rappels_diagnostics',
      'Rappels diagnostics',
      channelDescription: 'Rappels pour les diagnostics à suivre',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static const _detailsEntretien = NotificationDetails(
    android: AndroidNotificationDetails(
      'rappels_entretien',
      'Rappels entretien',
      channelDescription: 'Rappels des entretiens à prévoir',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Tunis'));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    _ready = true;
  }

  /// Notification immédiate pour tester (avec les infos d'un diagnostic).
  Future<void> showTest(Diagnostic d) async {
    await init();
    await _plugin.show(
      id: 999000,
      title: 'Car Care : ${d.voyant}',
      body: d.conseil,
      notificationDetails: _details,
    );
  }

  /// Notification de test générale (sans diagnostic).
  Future<void> showSimple(String titre, String texte) async {
    await init();
    await _plugin.show(
      id: 999001,
      title: titre,
      body: texte,
      notificationDetails: _details,
    );
  }

  int _joursAvantRappel(String gravite) {
    switch (gravite) {
      case 'urgent':
        return 1;
      case 'a_surveiller':
        return 14;
      default:
        return 30;
    }
  }

  /// Rappel automatique à 9h00 (délai selon la gravité).
  /// Retourne la date, ou null si déjà passée.
  Future<DateTime?> schedule(Diagnostic d) async {
    await init();
    if (d.id == null) return null;
    final base = DateTime.parse(d.date).add(
      Duration(days: _joursAvantRappel(d.gravite)),
    );
    final quand = DateTime(base.year, base.month, base.day, 9, 0);
    if (quand.isBefore(DateTime.now())) return null;
    final ok = await scheduleAt(d, quand);
    return ok ? quand : null;
  }

  /// Rappel à la date et l'heure choisies par l'utilisateur.
  Future<bool> scheduleAt(Diagnostic d, DateTime quand) async {
    await init();
    if (d.id == null) return false;
    if (quand.isBefore(DateTime.now())) return false;

    await _plugin.zonedSchedule(
      id: d.id!,
      title: 'Rappel : ${d.voyant}',
      body: 'Ce diagnostic est toujours actif. ${d.conseil}',
      scheduledDate: tz.TZDateTime.from(quand, tz.local),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }

  // ---------- Entretien ----------
  /// Notification d'entretien immédiate.
  Future<void> afficherEntretien(int id, String titre, String texte) async {
    await init();
    await _plugin.show(
      id: id,
      title: titre,
      body: texte,
      notificationDetails: _detailsEntretien,
    );
  }

  /// Rappel d'entretien programmé à [quand]. Retourne false si déjà passé.
  Future<bool> planifierEntretien(
      int id, String titre, String texte, DateTime quand) async {
    await init();
    if (quand.isBefore(DateTime.now())) return false;
    await _plugin.zonedSchedule(
      id: id,
      title: titre,
      body: texte,
      scheduledDate: tz.TZDateTime.from(quand, tz.local),
      notificationDetails: _detailsEntretien,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }

  Future<void> cancel(int id) async {
    await init();
    await _plugin.cancel(id: id);
  }

  /// Annule les rappels des diagnostics résolus.
  /// Ne recrée plus de rappel automatique, pour ne pas écraser la date
  /// choisie par l'utilisateur.
  Future<void> rescheduleAll() async {
    await init();
    final list = await DbHelper.instance.getAll();
    for (final d in list) {
      if (d.id == null) continue;
      if (d.etat != 'actif') {
        await cancel(d.id!);
      }
    }
  }
}
