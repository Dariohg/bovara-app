import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/database/app_database.dart';

// ─── Tokens ──────────────────────────────────────────────────────────────────
const _kBorder = Color(0xFFE8ECEF);
const _kPrimary = Color(0xFF111827);
const _kSec = Color(0xFF6B7280);
const _kAccent = Color(0xFF2E7D32);

class AnimalPreviewModal extends StatelessWidget {
  final GanadoData animal;

  const AnimalPreviewModal({super.key, required this.animal});

  Color _tipoColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return const Color(0xFF1565C0);
      case 'vaca':
        return const Color(0xFF7B1FA2);
      case 'torito':
        return const Color(0xFF0288D1);
      case 'becerra':
        return const Color(0xFFAD1457);
      case 'becerro':
        return const Color(0xFF0288D1);
      default:
        return _kSec;
    }
  }

  String _tipoLabel(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return 'Toro';
      case 'vaca':
        return 'Vaca';
      case 'becerro':
        return 'Becerro';
      case 'becerra':
        return 'Becerra';
      case 'torito':
        return 'Torito';
      default:
        return tipo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipoColor = _tipoColor(animal.tipo);
    final isVendido = animal.estado == 'vendido';
    final isMuerto = animal.estado == 'muerto';
    final estadoColor = isVendido
        ? const Color(0xFFB45309)
        : isMuerto
        ? const Color(0xFFB91C1C)
        : null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _kBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 32,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header verde ──────────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: _kAccent.withValues(alpha: 0.06),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: const Border(bottom: BorderSide(color: _kBorder)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _kAccent.withValues(alpha: 0.08),
                      border: Border.all(color: _kAccent, width: 2.5),
                      image: animal.imagenUrl != null
                          ? DecorationImage(
                              image: FileImage(File(animal.imagenUrl!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: animal.imagenUrl == null
                        ? const Icon(Icons.pets, size: 40, color: _kAccent)
                        : null,
                  ),
                  const SizedBox(height: 12),

                  // Arete / nombre
                  Text(
                    animal.numeroArete ?? 'Sin Arete',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _kPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (animal.nombre != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      animal.nombre!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _kSec,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  // Tipo badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tipoColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: tipoColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      _tipoLabel(animal.tipo),
                      style: TextStyle(
                        fontSize: 12,
                        color: tipoColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Estado ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: estadoColor ?? _kAccent,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    estadoColor != null
                        ? (isVendido ? 'Vendido' : 'Muerto')
                        : 'Activo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: estadoColor ?? _kAccent,
                    ),
                  ),
                ],
              ),
            ),

            // ── Botón cerrar ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF3F4F6),
                    foregroundColor: _kSec,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Cerrar',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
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
