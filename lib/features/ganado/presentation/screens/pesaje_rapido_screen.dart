import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../domain/ganado_domain_constants.dart';
import '../../domain/ganado_extensions.dart';

/// Registro rápido para la sesión de pesaje.
class _SessionEntry {
  final int pesajeId;
  final GanadoData animal;
  final double peso;
  final DateTime timestamp;

  const _SessionEntry({
    required this.pesajeId,
    required this.animal,
    required this.peso,
    required this.timestamp,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Pantalla principal — Pesaje Rapido (Modo Manga)
// ─────────────────────────────────────────────────────────────────────────────

class PesajeRapidoScreen extends ConsumerStatefulWidget {
  const PesajeRapidoScreen({super.key});

  @override
  ConsumerState<PesajeRapidoScreen> createState() => _PesajeRapidoScreenState();
}

class _PesajeRapidoScreenState extends ConsumerState<PesajeRapidoScreen> {
  final _searchController = TextEditingController();
  final _pesoController = TextEditingController();
  final _notasController = TextEditingController();
  final _pesoFocusNode = FocusNode();
  final _searchFocusNode = FocusNode();

  GanadoData? _selectedAnimal;
  double? _lastPeso;
  DateTime _sessionDate = DateTime.now();
  final List<_SessionEntry> _sessionPesajes = [];
  bool _showNotas = false;
  bool _isRegistering = false;

  @override
  void dispose() {
    _searchController.dispose();
    _pesoController.dispose();
    _notasController.dispose();
    _pesoFocusNode.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // ── Seleccionar animal ──────────────────────────────────────────────────

  Future<void> _selectAnimal(GanadoData animal) async {
    _searchController.clear();

    // Buscar ultimo pesaje
    double? lastPeso;
    try {
      final pesajes = await ref
          .read(appDatabaseProvider)
          .ganadoDao
          .watchPesajesPorAnimal(animal.id)
          .first;
      if (pesajes.isNotEmpty) {
        lastPeso = pesajes.first.peso;
      }
    } catch (_) {
      // Ignorar errores al obtener ultimo pesaje
    }

    setState(() {
      _selectedAnimal = animal;
      _lastPeso = lastPeso;
    });

    // Mover foco al campo de peso
    Future.delayed(const Duration(milliseconds: 150), () {
      _pesoFocusNode.requestFocus();
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedAnimal = null;
      _lastPeso = null;
      _pesoController.clear();
      _notasController.clear();
      _showNotas = false;
    });
    _searchFocusNode.requestFocus();
  }

  // ── Registrar peso ─────────────────────────────────────────────────────

  Future<void> _registrarPeso() async {
    final animal = _selectedAnimal;
    if (animal == null) return;

    final pesoText = _pesoController.text.trim().replaceAll(',', '.');
    final peso = double.tryParse(pesoText);
    if (peso == null || peso <= 0 || peso > 2000) {
      SnackbarUtils.showError(context, 'Ingresa un peso valido (1-2000 kg)');
      return;
    }

    setState(() => _isRegistering = true);

    try {
      // Insertar directamente via DAO para obtener el ID
      final pesajeId =
          await ref.read(appDatabaseProvider).ganadoDao.insertPesaje(
                PesajesCompanion(
                  ganadoId: Value(animal.id),
                  peso: Value(peso),
                  fecha: Value(_sessionDate),
                  notas: _notasController.text.trim().isNotEmpty
                      ? Value(_notasController.text.trim())
                      : const Value(null),
                ),
              );

      HapticFeedback.mediumImpact();

      setState(() {
        _sessionPesajes.insert(
          0,
          _SessionEntry(
            pesajeId: pesajeId,
            animal: animal,
            peso: peso,
            timestamp: DateTime.now(),
          ),
        );
        _selectedAnimal = null;
        _lastPeso = null;
        _pesoController.clear();
        _notasController.clear();
        _showNotas = false;
        _isRegistering = false;
      });

      if (mounted) {
        SnackbarUtils.showSuccess(
          context,
          'Peso registrado: ${NumberFormat('#,##0.0', 'es_MX').format(peso)} kg',
        );
      }

      // Regresar foco al buscador
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _searchFocusNode.requestFocus();
      });
    } catch (e) {
      setState(() => _isRegistering = false);
      if (mounted) {
        SnackbarUtils.showError(context, 'Error al registrar peso');
      }
    }
  }

  // ── Eliminar pesaje de la sesion ────────────────────────────────────────

  Future<void> _eliminarPesaje(int index) async {
    final entry = _sessionPesajes[index];
    try {
      await ref
          .read(ganadoRepositoryProvider)
          .eliminarPesaje(entry.pesajeId);
      HapticFeedback.lightImpact();
      setState(() => _sessionPesajes.removeAt(index));
      if (mounted) {
        SnackbarUtils.showSuccess(context, 'Pesaje eliminado');
      }
    } catch (_) {
      if (mounted) {
        SnackbarUtils.showError(context, 'Error al eliminar pesaje');
      }
    }
  }

  // ── Cambiar fecha de sesion ─────────────────────────────────────────────

  Future<void> _pickSessionDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sessionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.accent,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _sessionDate = picked);
    }
  }

  // ── Validacion del peso ────────────────────────────────────────────────

  bool get _isPesoValid {
    final text = _pesoController.text.trim().replaceAll(',', '.');
    final peso = double.tryParse(text);
    return peso != null && peso > 0 && peso <= 2000;
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final allGanadoAsync = ref.watch(allGanadoProvider);
    final dateFormat = DateFormat('dd MMM yyyy', 'es_MX');

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Regresar',
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            const Text(
              'Pesaje Rapido',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            if (_sessionPesajes.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.s8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  '${_sessionPesajes.length}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Fecha de sesion',
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
            onPressed: _pickSessionDate,
          ),
          const SizedBox(width: AppSpacing.s8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            // Fecha de sesion
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s8,
              ),
              color: AppColors.surfaceSub,
              child: Row(
                children: [
                  const Icon(
                    Icons.event_rounded,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    'Fecha: ${dateFormat.format(_sessionDate)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (_isToday(_sessionDate))
                    Container(
                      margin: const EdgeInsets.only(left: AppSpacing.s8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Hoy',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Contenido principal
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.s16),
                children: [
                  // ── Busqueda de animal ────────────────────────────
                  if (_selectedAnimal == null) ...[
                    _buildSearchSection(allGanadoAsync),
                  ] else ...[
                    _buildSelectedAnimalCard(),
                    const SizedBox(height: AppSpacing.s16),
                    _buildPesoInput(),
                  ],

                  const SizedBox(height: AppSpacing.s24),

                  // ── Lista de sesion ───────────────────────────────
                  _buildSessionList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Seccion de busqueda ─────────────────────────────────────────────────

  Widget _buildSearchSection(AsyncValue<List<GanadoData>> allGanadoAsync) {
    final query = _searchController.text.trim().toLowerCase();
    final showResults = query.length >= 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        const Text(
          'Buscar animal',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.s8),

        // Campo de busqueda
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Buscar por arete o nombre...',
              hintStyle:
                  const TextStyle(color: AppColors.textMuted, fontSize: 14),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.textMuted,
                size: 22,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded,
                          size: 18, color: AppColors.textMuted),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            ),
          ),
        ),

        // Resultados de busqueda
        if (showResults)
          allGanadoAsync.when(
            loading: () => Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s12),
              child: Center(
                child:
                    SizedBox(width: 24, height: 24, child: Semantics(label: 'Cargando', child: CircularProgressIndicator(strokeWidth: 2))),
              ),
            ),
            error: (_, __) => const Padding(
              padding: EdgeInsets.only(top: AppSpacing.s12),
              child: Text(
                'Error al cargar animales',
                style: TextStyle(color: AppColors.danger, fontSize: 13),
              ),
            ),
            data: (allGanado) {
              final filtered = allGanado
                  .where((g) =>
                      g.estado == GanadoEstado.activo &&
                      g.searchText.contains(query))
                  .take(5)
                  .toList();

              if (filtered.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.s16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'No se encontraron animales activos',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return Container(
                margin: const EdgeInsets.only(top: AppSpacing.s8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < filtered.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: AppColors.borderSub),
                      _SearchResultTile(
                        animal: filtered[i],
                        onTap: () => _selectAnimal(filtered[i]),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  // ── Card del animal seleccionado ────────────────────────────────────────

  Widget _buildSelectedAnimalCard() {
    final animal = _selectedAnimal!;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icono tipo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _tipoColor(animal.tipo).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              _tipoIcon(animal.tipo),
              size: 24,
              color: _tipoColor(animal.tipo),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  animal.displayTitle(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      animal.areteConHash,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: _tipoColor(animal.tipo).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        animal.tipoLegible,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _tipoColor(animal.tipo),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s4),
                Row(
                  children: [
                    Icon(
                      Icons.scale_rounded,
                      size: 14,
                      color: _lastPeso != null
                          ? AppColors.textTertiary
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      _lastPeso != null
                          ? 'Ultimo peso: ${NumberFormat('#,##0.0', 'es_MX').format(_lastPeso!)} kg'
                          : 'Sin pesajes previos',
                      style: TextStyle(
                        fontSize: 12,
                        color: _lastPeso != null
                            ? AppColors.textTertiary
                            : AppColors.textMuted,
                        fontStyle: _lastPeso == null
                            ? FontStyle.italic
                            : FontStyle.normal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Boton cerrar
          IconButton(
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
            onPressed: _clearSelection,
            tooltip: 'Cambiar animal',
          ),
        ],
      ),
    );
  }

  // ── Input de peso ──────────────────────────────────────────────────────

  Widget _buildPesoInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Peso input grande
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s24,
            vertical: AppSpacing.s20,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pesoController,
                      focusNode: _pesoFocusNode,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.center,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) {
                        if (_isPesoValid) _registrarPeso();
                      },
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -1,
                      ),
                      decoration: const InputDecoration(
                        hintText: '0.0',
                        hintStyle: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDisabled,
                          letterSpacing: -1,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d{0,4}[.,]?\d{0,2}'),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'kg',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),

              // Referencia del ultimo peso
              if (_lastPeso != null) ...[
                const SizedBox(height: AppSpacing.s8),
                _buildDiffBadge(),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.s12),

        // Toggle notas
        GestureDetector(
          onTap: () => setState(() => _showNotas = !_showNotas),
          child: Row(
            children: [
              Icon(
                _showNotas ? Icons.note_rounded : Icons.note_add_rounded,
                size: 16,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.s4),
              Text(
                _showNotas ? 'Ocultar notas' : 'Agregar notas (opcional)',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // Campo de notas
        if (_showNotas) ...[
          const SizedBox(height: AppSpacing.s8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: _notasController,
              maxLines: 2,
              style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Notas del pesaje...',
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.s16),

        // Boton registrar
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed:
                _isPesoValid && !_isRegistering ? _registrarPeso : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.surfaceSub,
              disabledForegroundColor: AppColors.textMuted,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
            child: _isRegistering
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: Semantics(
                      label: 'Cargando',
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.scale_rounded, size: 22),
                      SizedBox(width: AppSpacing.s8),
                      Text(
                        'Registrar Peso',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ── Badge de diferencia de peso ─────────────────────────────────────────

  Widget _buildDiffBadge() {
    final text = _pesoController.text.trim().replaceAll(',', '.');
    final currentPeso = double.tryParse(text);
    if (currentPeso == null || _lastPeso == null) {
      return const SizedBox.shrink();
    }

    final diff = currentPeso - _lastPeso!;
    final isPositive = diff > 0;
    final isNegative = diff < 0;
    final color = isPositive
        ? AppColors.accent
        : isNegative
            ? AppColors.danger
            : AppColors.textTertiary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        '${isPositive ? "+" : ""}${NumberFormat('#,##0.0', 'es_MX').format(diff)} kg vs anterior',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // ── Lista de sesion ─────────────────────────────────────────────────────

  Widget _buildSessionList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            const Icon(
              Icons.checklist_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.s8),
            const Text(
              'Sesion actual',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              _sessionPesajes.isEmpty
                  ? 'Sin pesajes'
                  : '${_sessionPesajes.length} ${_sessionPesajes.length == 1 ? "animal pesado" : "animales pesados"}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),

        if (_sessionPesajes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.s32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.scale_rounded,
                  size: 40,
                  color: AppColors.textDisabled,
                ),
                SizedBox(height: AppSpacing.s12),
                Text(
                  'Los pesajes registrados apareceran aqui',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else ...[
          // Lista de pesajes
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (int i = 0; i < _sessionPesajes.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.borderSub,
                    ),
                  _SessionPesajeTile(
                    entry: _sessionPesajes[i],
                    onDelete: () => _showDeleteConfirmation(i),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),

          // Resumen
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceSub,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.analytics_outlined,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  'Peso promedio: ${NumberFormat('#,##0.0', 'es_MX').format(_promedioPeso())} kg',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ── Confirmacion de eliminacion ─────────────────────────────────────────

  void _showDeleteConfirmation(int index) {
    final entry = _sessionPesajes[index];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: const Text(
          'Eliminar pesaje',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Se eliminara el pesaje de ${entry.animal.displayTitle()} '
          '(${NumberFormat('#,##0.0', 'es_MX').format(entry.peso)} kg). Esta accion no se puede deshacer.',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _eliminarPesaje(index);
            },
            child: const Text(
              'Eliminar',
              style: TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  double _promedioPeso() {
    if (_sessionPesajes.isEmpty) return 0;
    final sum = _sessionPesajes.fold<double>(0, (s, e) => s + e.peso);
    return sum / _sessionPesajes.length;
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Color _tipoColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return AppColors.tipoToro;
      case 'vaca':
        return AppColors.tipoVaca;
      case 'becerro':
      case 'torito':
        return AppColors.tipoBecerro;
      case 'becerra':
        return AppColors.tipoBecerra;
      default:
        return AppColors.textTertiary;
    }
  }

  IconData _tipoIcon(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return Icons.male_rounded;
      case 'vaca':
        return Icons.female_rounded;
      case 'becerro':
      case 'torito':
        return Icons.child_care_rounded;
      case 'becerra':
        return Icons.child_friendly_rounded;
      default:
        return Icons.pets_rounded;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tile de resultado de busqueda
// ─────────────────────────────────────────────────────────────────────────────

class _SearchResultTile extends StatelessWidget {
  final GanadoData animal;
  final VoidCallback onTap;

  const _SearchResultTile({required this.animal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _tipoColor(animal.tipo).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                _tipoIcon(animal.tipo),
                size: 20,
                color: _tipoColor(animal.tipo),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    animal.displayTitle(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        animal.areteConHash,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Text(
                        animal.tipoLegible,
                        style: TextStyle(
                          fontSize: 12,
                          color: _tipoColor(animal.tipo),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Color _tipoColor(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return AppColors.tipoToro;
      case 'vaca':
        return AppColors.tipoVaca;
      case 'becerro':
      case 'torito':
        return AppColors.tipoBecerro;
      case 'becerra':
        return AppColors.tipoBecerra;
      default:
        return AppColors.textTertiary;
    }
  }

  IconData _tipoIcon(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'toro':
        return Icons.male_rounded;
      case 'vaca':
        return Icons.female_rounded;
      case 'becerro':
      case 'torito':
        return Icons.child_care_rounded;
      case 'becerra':
        return Icons.child_friendly_rounded;
      default:
        return Icons.pets_rounded;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tile de pesaje en la sesion
// ─────────────────────────────────────────────────────────────────────────────

class _SessionPesajeTile extends StatelessWidget {
  final _SessionEntry entry;
  final VoidCallback onDelete;

  const _SessionPesajeTile({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm', 'es_MX');

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 20,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.animal.displayTitle(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${entry.animal.areteConHash}  ${timeFormat.format(entry.timestamp)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${NumberFormat('#,##0.0', 'es_MX').format(entry.peso)} kg',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
            onPressed: onDelete,
            tooltip: 'Eliminar pesaje',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}
