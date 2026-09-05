import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

// ─── Tokens compartidos entre las pantallas de reportes de vacunas ──────────
const kVrBg = AppColors.bg;
const kVrSurface = AppColors.surface;
const kVrBorder = AppColors.border;
const kVrPrimary = AppColors.textPrimary;
const kVrSec = AppColors.textTertiary;
const kVrMuted = AppColors.textMuted;
const kVrAccent = AppColors.accent;

// Colores por tipo (consistente con health_history_widget)
const kVrTipoColors = {
  'Vacuna': AppColors.saludVacuna,
  'Desparasitación': AppColors.saludDesparasitacion,
  'Vitamina': AppColors.saludVitamina,
  'Tratamiento': AppColors.saludTratamiento,
};
const kVrTipoIcons = {
  'Vacuna': Icons.vaccines_outlined,
  'Desparasitación': Icons.bug_report_outlined,
  'Vitamina': Icons.bolt_outlined,
  'Tratamiento': Icons.medical_services_outlined,
};
