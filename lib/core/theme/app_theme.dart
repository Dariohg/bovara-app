import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Tokens de color — única fuente de verdad para toda la app.
// Reemplaza los literales Color(0xFF...) dispersos en pantallas y widgets.
// ─────────────────────────────────────────────────────────────────────────────

abstract final class AppColors {
  // ── Fondos ────────────────────────────────────────────────────────────────
  static const bg = Color(0xFFF8F9FA); // Scaffold / fondo general
  static const surface = Color(0xFFFFFFFF); // Cards, inputs, sheets
  static const surfaceSub = Color(0xFFF3F4F6); // Dividers, sub-superficies

  // ── Bordes ────────────────────────────────────────────────────────────────
  static const border = Color(0xFFE8ECEF);
  static const borderSub = Color(0xFFF3F4F6);

  // ── Texto ─────────────────────────────────────────────────────────────────
  static const textPrimary = Color(0xFF111827); // Títulos, datos principales
  static const textSecondary = Color(0xFF374151); // Subtítulos, labels
  static const textTertiary = Color(0xFF6B7280); // Metadatos, captions
  static const textMuted = Color(0xFF9CA3AF); // Placeholders, hints
  static const textDisabled = Color(0xFFD1D5DB); // Íconos desactivados

  // ── Accent principal ──────────────────────────────────────────────────────
  static const accent = Color(0xFF2E7D32); // Verde Bovara — primario
  static const accentDark = Color(0xFF1B5E20); // Verde oscuro (presionado)

  // ── Estados semánticos ────────────────────────────────────────────────────
  static const danger = Color(0xFFB91C1C); // Muerto, error, eliminar
  static const warning = Color(0xFFB45309); // Vendido, precaución
  static const warningAmber = Color(0xFFF59E0B); // Alertas UI, ámbar
  static const info = Color(0xFF0277BD); // Info, datos neutros
  static const infoLight = Color(0xFF0288D1); // Variante clara de info

  // ── Tipos de animal ───────────────────────────────────────────────────────
  static const tipoToro = Color(0xFF1565C0);
  static const tipoVaca = Color(0xFF7B1FA2);
  static const tipoBecerro = Color(0xFF0288D1); // también Torito
  static const tipoBecerra = Color(0xFFAD1457);

  // ── Eventos sanitarios ────────────────────────────────────────────────────
  static const saludVacuna = Color(0xFF1565C0);
  static const saludDesparasitacion = Color(0xFF6A1B9A);
  static const saludVitamina = Color(0xFFE65100);
  static const saludTratamiento = Color(0xFFB91C1C);

  // ── Reproducción ──────────────────────────────────────────────────────────
  static const reproCelo = Color(0xFFEC4899);
  static const reproServicio = Color(0xFF7C3AED); // monta / inseminación
  static const reproPrenez = Color(0xFF16A34A);
  static const reproRetornoCelo = Color(0xFF9D174D);
  static const reproParto = Color(0xFF166534);
  static const reproCierreManual = Color(0xFF374151);
}

// ─────────────────────────────────────────────────────────────────────────────
// Espaciado semántico — escala de 4 px
// ─────────────────────────────────────────────────────────────────────────────

abstract final class AppSpacing {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
  static const s48 = 48.0;
}

// ─────────────────────────────────────────────────────────────────────────────
// Border radius semánticos
// ─────────────────────────────────────────────────────────────────────────────

abstract final class AppRadius {
  static const sm = 8.0; // Chips pequeños, badges
  static const md = 12.0; // Inputs, cards compactos
  static const lg = 14.0; // Cards de lista
  static const xl = 16.0; // Cards sección, modales
  static const xxl = 20.0; // Sheets, diálogos
}

// ─────────────────────────────────────────────────────────────────────────────
// ThemeData — construido sobre los tokens anteriores
// ─────────────────────────────────────────────────────────────────────────────

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
    ),
    scaffoldBackgroundColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: AppColors.textPrimary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      labelStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 14),
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.borderSub,
      space: 1,
      thickness: 1,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
  );
}
