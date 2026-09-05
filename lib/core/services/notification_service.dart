import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

import 'app_logger.dart';

/// Notification ID scheme:
///   Individual sanitario event  → eventoId  (DB autoincrement, < 100_000 in practice)
///   Batch lote                  → eventoId por animal (mismo esquema sanitario)
///   Reproductivo 7-day warning  → ganadoId * 1000 + 100
///   Reproductivo same-day       → ganadoId * 1000 + 101
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static const _channelId = 'bovara_recordatorios';
  static const _channelName = 'Recordatorios Bovara';
  static const _channelDesc = 'Recordatorios de vacunas y partos';

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/launcher_icon');
    const ios = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  }

  /// Programa una notificación en [fecha]. Si [fecha] ya pasó, no hace nada.
  /// Retorna true si se programó, false si la fecha ya pasó.
  static Future<bool> programar({
    required int id,
    required String titulo,
    required String cuerpo,
    required DateTime fecha,
  }) async {
    if (fecha.isBefore(DateTime.now())) return false;

    try {
      await _plugin.zonedSchedule(
        id,
        titulo,
        cuerpo,
        tz.TZDateTime.from(fecha, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
    } catch (e, st) {
      AppLogger.error(e, st, 'NotificationService.programar');
      return false;
    }
  }

  static Future<void> cancelar(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (e, st) {
      AppLogger.error(e, st, 'NotificationService.cancelar');
    }
  }

  /// Cancela las notificaciones de reproductivo de un animal.
  /// Las notificaciones de eventos sanitarios individuales se cancelan
  /// por separado al eliminar el evento (cancelar(eventoId)).
  static Future<void> cancelarPorAnimal(int ganadoId) async {
    await _plugin.cancel(ganadoId * 1000 + 100);
    await _plugin.cancel(ganadoId * 1000 + 101);
  }
}
