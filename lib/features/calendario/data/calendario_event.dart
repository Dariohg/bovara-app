import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Categorías de eventos unificadas para el calendario
enum EventoCategoria {
  vacunacion,
  desparasitacion,
  vitamina,
  tratamiento,
  reproduccion,
  parto,
  pesaje,
  bitacora,
  salida,
}

/// Evento unificado del calendario — combina datos de todas las fuentes
class CalendarioEvent {
  final DateTime fecha;
  final String titulo;
  final String? subtitulo;
  final EventoCategoria categoria;
  final int? ganadoId;
  final String? ganadoNombre;
  final String? ganadoArete;

  const CalendarioEvent({
    required this.fecha,
    required this.titulo,
    this.subtitulo,
    required this.categoria,
    this.ganadoId,
    this.ganadoNombre,
    this.ganadoArete,
  });

  Color get color => categoriaColor(categoria);
  IconData get icon => categoriaIcon(categoria);
  String get categoriaLabel => categoriaDisplayName(categoria);

  static Color categoriaColor(EventoCategoria cat) {
    switch (cat) {
      case EventoCategoria.vacunacion:
        return AppColors.saludVacuna;
      case EventoCategoria.desparasitacion:
        return AppColors.saludDesparasitacion;
      case EventoCategoria.vitamina:
        return AppColors.saludVitamina;
      case EventoCategoria.tratamiento:
        return AppColors.saludTratamiento;
      case EventoCategoria.reproduccion:
        return AppColors.reproServicio;
      case EventoCategoria.parto:
        return AppColors.reproParto;
      case EventoCategoria.pesaje:
        return const Color(0xFFE65100);
      case EventoCategoria.bitacora:
        return const Color(0xFF795548);
      case EventoCategoria.salida:
        return AppColors.warning;
    }
  }

  static IconData categoriaIcon(EventoCategoria cat) {
    switch (cat) {
      case EventoCategoria.vacunacion:
        return Icons.vaccines_rounded;
      case EventoCategoria.desparasitacion:
        return Icons.bug_report_rounded;
      case EventoCategoria.vitamina:
        return Icons.local_pharmacy_rounded;
      case EventoCategoria.tratamiento:
        return Icons.healing_rounded;
      case EventoCategoria.reproduccion:
        return Icons.favorite_rounded;
      case EventoCategoria.parto:
        return Icons.child_care_rounded;
      case EventoCategoria.pesaje:
        return Icons.monitor_weight_rounded;
      case EventoCategoria.bitacora:
        return Icons.book_rounded;
      case EventoCategoria.salida:
        return Icons.logout_rounded;
    }
  }

  static String categoriaDisplayName(EventoCategoria cat) {
    switch (cat) {
      case EventoCategoria.vacunacion:
        return 'Vacunacion';
      case EventoCategoria.desparasitacion:
        return 'Desparasitacion';
      case EventoCategoria.vitamina:
        return 'Vitamina';
      case EventoCategoria.tratamiento:
        return 'Tratamiento';
      case EventoCategoria.reproduccion:
        return 'Reproduccion';
      case EventoCategoria.parto:
        return 'Parto';
      case EventoCategoria.pesaje:
        return 'Pesaje';
      case EventoCategoria.bitacora:
        return 'Bitacora';
      case EventoCategoria.salida:
        return 'Salida';
    }
  }
}
