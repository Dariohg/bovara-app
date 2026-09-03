import 'package:flutter/material.dart';

// ─── Tokens compartidos entre las pantallas de reportes de vacunas ──────────
const kVrBg = Color(0xFFF8F9FA);
const kVrSurface = Colors.white;
const kVrBorder = Color(0xFFE8ECEF);
const kVrPrimary = Color(0xFF111827);
const kVrSec = Color(0xFF6B7280);
const kVrMuted = Color(0xFF9CA3AF);
const kVrAccent = Color(0xFF2E7D32);

// Colores por tipo (consistente con health_history_widget)
const kVrTipoColors = {
  'Vacuna': Color(0xFF1565C0),
  'Desparasitación': Color(0xFF6A1B9A),
  'Vitamina': Color(0xFFE65100),
  'Tratamiento': Color(0xFFB91C1C),
};
const kVrTipoIcons = {
  'Vacuna': Icons.vaccines_outlined,
  'Desparasitación': Icons.bug_report_outlined,
  'Vitamina': Icons.bolt_outlined,
  'Tratamiento': Icons.medical_services_outlined,
};
