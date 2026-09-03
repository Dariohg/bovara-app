import 'package:home_widget/home_widget.dart';
import '../database/app_database.dart';

class WidgetService {
  static const _androidWidgetName = 'BovaraWidgetProvider';

  /// Actualiza los datos del widget con las stats actuales
  static Future<void> updateWidgetData(AppDatabase db) async {
    try {
      final allGanado = await db.ganadoDao.getAllGanado();
      final activos = allGanado.where((g) => g.estado == 'activo').toList();

      // Conteos por tipo
      int vacas = 0, toros = 0, becerros = 0, becerras = 0;
      for (final g in activos) {
        switch (g.tipo.toLowerCase()) {
          case 'vaca':
            vacas++;
          case 'toro':
            toros++;
          case 'becerro' || 'torito':
            becerros++;
          case 'becerra':
            becerras++;
        }
      }

      // Contar alertas de multiples tipos
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      int alertasCount = 0;

      // 1. Vacunas vencidas / proximas
      final eventosSanitarios = await db.saludDao.getEventosSanitariosPorRango(
        now.subtract(const Duration(days: 365)),
        now,
      );
      for (final e in eventosSanitarios) {
        if (e.proximaDosis != null && e.proximaDosis!.isBefore(now)) {
          alertasCount++;
        }
      }

      // 2. Partos proximos (30 dias)
      final end30 = today.add(const Duration(days: 30));
      final partos = await db.reproduccionDao.getProximosPartos(today, end30);
      alertasCount += partos.length;

      // 3. Becerros en edad de destete (7-10 meses)
      for (final g in activos) {
        final tipo = g.tipo.toLowerCase();
        if (tipo != 'becerro' && tipo != 'becerra' && tipo != 'torito') continue;
        if (g.fechaNacimiento == null) continue;
        final edadMeses =
            (today.difference(g.fechaNacimiento!).inDays / 30.44).floor();
        if (edadMeses >= 7 && edadMeses <= 10) alertasCount++;
      }

      // 4. Animales sin pesar >60 dias
      final allPesajes = await db.ganadoDao.getAllPesajes();
      final ultimoPesaje = <int, DateTime>{};
      for (final p in allPesajes) {
        final prev = ultimoPesaje[p.ganadoId];
        if (prev == null || p.fecha.isAfter(prev)) {
          ultimoPesaje[p.ganadoId] = p.fecha;
        }
      }
      for (final g in activos) {
        final last = ultimoPesaje[g.id];
        if (last == null) {
          if (today.difference(g.fechaRegistro).inDays > 60) alertasCount++;
        } else {
          if (today.difference(last).inDays > 60) alertasCount++;
        }
      }

      // Escribir datos
      await Future.wait([
        HomeWidget.saveWidgetData<int>('total', activos.length),
        HomeWidget.saveWidgetData<int>('vacas', vacas),
        HomeWidget.saveWidgetData<int>('toros', toros),
        HomeWidget.saveWidgetData<int>('becerros', becerros),
        HomeWidget.saveWidgetData<int>('becerras', becerras),
        HomeWidget.saveWidgetData<int>('alertas', alertasCount),
        HomeWidget.saveWidgetData<String>('updated', _formatDate(now)),
      ]);

      // Notificar al widget que se actualice
      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
      );
    } catch (_) {
      // Silenciar errores del widget -- no es critico
    }
  }

  static String _formatDate(DateTime dt) {
    // formato: "22 ago 14:30"
    const meses = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${dt.day} ${meses[dt.month - 1]} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
