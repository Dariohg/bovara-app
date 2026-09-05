import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/calendario_event.dart';

class CalendarioGrid extends StatelessWidget {
  final DateTime mes;
  final DateTime? diaSeleccionado;
  final Map<int, Set<EventoCategoria>> eventosPorDia;
  final ValueChanged<DateTime> onDiaTap;

  const CalendarioGrid({
    super.key,
    required this.mes,
    this.diaSeleccionado,
    required this.eventosPorDia,
    required this.onDiaTap,
  });

  @override
  Widget build(BuildContext context) {
    final primerDia = DateTime(mes.year, mes.month);
    final ultimoDia = DateTime(mes.year, mes.month + 1, 0);
    final diasEnMes = ultimoDia.day;

    // Lunes = 1, ajustar para que la semana empiece en Domingo (0)
    final primerDiaSemana = primerDia.weekday % 7;

    final hoy = DateTime.now();
    final esHoyEnEsteMes =
        hoy.year == mes.year && hoy.month == mes.month;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header dias de la semana
          _WeekdayHeader(),
          const SizedBox(height: AppSpacing.s8),
          // Grid de dias
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              childAspectRatio: 0.85,
            ),
            itemCount: primerDiaSemana + diasEnMes,
            itemBuilder: (context, index) {
              if (index < primerDiaSemana) {
                return const SizedBox.shrink();
              }
              final dia = index - primerDiaSemana + 1;
              final fecha = DateTime(mes.year, mes.month, dia);
              final esHoy = esHoyEnEsteMes && dia == hoy.day;
              final seleccionado = diaSeleccionado != null &&
                  diaSeleccionado!.year == fecha.year &&
                  diaSeleccionado!.month == fecha.month &&
                  diaSeleccionado!.day == fecha.day;
              final categorias = eventosPorDia[dia];

              return _DiaCell(
                dia: dia,
                esHoy: esHoy,
                seleccionado: seleccionado,
                categorias: categorias,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onDiaTap(fecha);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  static const _dias = ['D', 'L', 'M', 'M', 'J', 'V', 'S'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _dias
          .map((d) => Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }
}

class _DiaCell extends StatelessWidget {
  final int dia;
  final bool esHoy;
  final bool seleccionado;
  final Set<EventoCategoria>? categorias;
  final VoidCallback onTap;

  const _DiaCell({
    required this.dia,
    required this.esHoy,
    required this.seleccionado,
    this.categorias,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tieneEventos = categorias != null && categorias!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Numero del dia
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: seleccionado
                  ? AppColors.accent
                  : esHoy
                      ? AppColors.accent.withValues(alpha: 0.1)
                      : Colors.transparent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$dia',
              style: TextStyle(
                fontSize: 14,
                fontWeight:
                    seleccionado || esHoy ? FontWeight.w700 : FontWeight.w500,
                color: seleccionado
                    ? Colors.white
                    : esHoy
                        ? AppColors.accent
                        : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 3),
          // Dots de eventos (max 4 visibles)
          SizedBox(
            height: 6,
            child: tieneEventos
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: categorias!
                        .take(4)
                        .map((cat) => Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                color: seleccionado
                                    ? Colors.white.withValues(alpha: 0.8)
                                    : CalendarioEvent.categoriaColor(cat),
                                shape: BoxShape.circle,
                              ),
                            ))
                        .toList(),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
