import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Categorias de gasto
// ─────────────────────────────────────────────────────────────────────────────

enum CategoriaGasto {
  alimentacion,
  medicamento,
  manoObra,
  mantenimiento,
  combustible,
  aguaElectricidad,
  otro,
}

// ─────────────────────────────────────────────────────────────────────────────
// Categorias de ingreso
// ─────────────────────────────────────────────────────────────────────────────

enum CategoriaIngreso {
  leche,
  apoyoGobierno,
  otro,
}

// ─────────────────────────────────────────────────────────────────────────────
// Mapeo de valor almacenado en DB ↔ enum
// ─────────────────────────────────────────────────────────────────────────────

const Map<CategoriaGasto, String> categoriaGastoKey = {
  CategoriaGasto.alimentacion: 'alimentacion',
  CategoriaGasto.medicamento: 'medicamento',
  CategoriaGasto.manoObra: 'mano_obra',
  CategoriaGasto.mantenimiento: 'mantenimiento',
  CategoriaGasto.combustible: 'combustible',
  CategoriaGasto.aguaElectricidad: 'agua_electricidad',
  CategoriaGasto.otro: 'otro',
};

const Map<CategoriaIngreso, String> categoriaIngresoKey = {
  CategoriaIngreso.leche: 'leche',
  CategoriaIngreso.apoyoGobierno: 'apoyo_gobierno',
  CategoriaIngreso.otro: 'otro',
};

// ─────────────────────────────────────────────────────────────────────────────
// Nombres legibles (español)
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, String> categoriaNombre = {
  // Gastos
  'alimentacion': 'Alimentacion',
  'medicamento': 'Medicamento',
  'mano_obra': 'Mano de obra',
  'mantenimiento': 'Mantenimiento',
  'combustible': 'Combustible',
  'agua_electricidad': 'Agua / Electricidad',
  // Ingresos
  'leche': 'Leche',
  'apoyo_gobierno': 'Apoyo de gobierno',
  // Compartido
  'otro': 'Otro',
  // Especial (solo lectura, de EventosSalida)
  'venta_ganado': 'Venta de ganado',
};

// ─────────────────────────────────────────────────────────────────────────────
// Iconos por categoría
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, IconData> categoriaIcono = {
  'alimentacion': Icons.grass_rounded,
  'medicamento': Icons.medication_rounded,
  'mano_obra': Icons.engineering_rounded,
  'mantenimiento': Icons.build_rounded,
  'combustible': Icons.local_gas_station_rounded,
  'agua_electricidad': Icons.water_drop_rounded,
  'leche': Icons.water_rounded,
  'apoyo_gobierno': Icons.account_balance_rounded,
  'otro': Icons.more_horiz_rounded,
  'venta_ganado': Icons.monetization_on_rounded,
};

// ─────────────────────────────────────────────────────────────────────────────
// Colores por categoría
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, Color> categoriaColor = {
  'alimentacion': AppColors.accent,
  'medicamento': AppColors.saludTratamiento,
  'mano_obra': AppColors.warning,
  'mantenimiento': AppColors.info,
  'combustible': AppColors.saludVitamina,
  'agua_electricidad': AppColors.infoLight,
  'leche': AppColors.accent,
  'apoyo_gobierno': AppColors.tipoToro,
  'otro': AppColors.textTertiary,
  'venta_ganado': AppColors.accent,
};

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

/// Todas las keys de gasto válidas.
List<String> get categoriasGastoKeys =>
    categoriaGastoKey.values.toList(growable: false);

/// Todas las keys de ingreso válidas.
List<String> get categoriasIngresoKeys =>
    categoriaIngresoKey.values.toList(growable: false);

String nombreCategoria(String key) => categoriaNombre[key] ?? key;
IconData iconoCategoria(String key) =>
    categoriaIcono[key] ?? Icons.help_outline_rounded;
Color colorCategoria(String key) =>
    categoriaColor[key] ?? AppColors.textTertiary;
