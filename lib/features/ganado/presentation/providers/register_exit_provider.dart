import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/app_logger.dart';
import '../../domain/ganado_domain_constants.dart';
import '../../data/ganado_repository_impl.dart';
import '../../../home/presentation/providers/home_providers.dart';

class RegisterExitState {
  final String tipoEvento; // SalidaTipoEvento.venta o SalidaTipoEvento.muerte
  final DateTime fechaEvento;

  // VENTA
  final String tipoVenta; // 'kilo' o 'bulto'
  final double? pesoFinal;
  final double? precioPorKilo;
  final double? precioTotal;
  final String comprador;

  // MUERTE
  final String causaMuerte; // 'enfermedad', 'accidente', 'desconocido'

  final String observaciones;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  const RegisterExitState({
    this.tipoEvento = SalidaTipoEvento.venta,
    required this.fechaEvento,
    this.tipoVenta = 'bulto',
    this.pesoFinal,
    this.precioPorKilo,
    this.precioTotal,
    this.comprador = '',
    this.causaMuerte = 'enfermedad',
    this.observaciones = '',
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  RegisterExitState copyWith({
    String? tipoEvento,
    DateTime? fechaEvento,
    String? tipoVenta,
    double? pesoFinal,
    double? precioPorKilo,
    double? precioTotal,
    String? comprador,
    String? causaMuerte,
    String? observaciones,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
  }) {
    return RegisterExitState(
      tipoEvento: tipoEvento ?? this.tipoEvento,
      fechaEvento: fechaEvento ?? this.fechaEvento,
      tipoVenta: tipoVenta ?? this.tipoVenta,
      pesoFinal: pesoFinal ?? this.pesoFinal,
      precioPorKilo: precioPorKilo ?? this.precioPorKilo,
      precioTotal: precioTotal ?? this.precioTotal,
      comprador: comprador ?? this.comprador,
      causaMuerte: causaMuerte ?? this.causaMuerte,
      observaciones: observaciones ?? this.observaciones,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
    );
  }
}

class RegisterExitNotifier extends StateNotifier<RegisterExitState> {
  final GanadoRepository _repository;

  RegisterExitNotifier(this._repository)
    : super(RegisterExitState(fechaEvento: DateTime.now()));

  void setTipoEvento(String tipo) {
    if (!SalidaTipoEvento.esValido(tipo)) return;
    state = state.copyWith(tipoEvento: tipo);
  }

  void setFechaEvento(DateTime fecha) =>
      state = state.copyWith(fechaEvento: fecha);
  void setObservaciones(String obs) =>
      state = state.copyWith(observaciones: obs);

  // LOGICA VENTA
  void setTipoVenta(String tipo) {
    state = state.copyWith(
      tipoVenta: tipo,
    );
  }

  void setComprador(String val) => state = state.copyWith(comprador: val);

  void updatePeso(String val) {
    final peso = double.tryParse(val);
    state = state.copyWith(pesoFinal: peso);
    _calculateTotal();
  }

  void updatePrecioKilo(String val) {
    final precio = double.tryParse(val);
    state = state.copyWith(precioPorKilo: precio);
    _calculateTotal();
  }

  void updatePrecioTotalDirecto(String val) {
    final total = double.tryParse(val);
    state = state.copyWith(precioTotal: total);
  }

  void _calculateTotal() {
    if (state.tipoVenta == 'kilo' &&
        state.pesoFinal != null &&
        state.precioPorKilo != null) {
      final total = state.pesoFinal! * state.precioPorKilo!;
      state = state.copyWith(precioTotal: total);
    }
  }

  // LOGICA MUERTE
  void setCausaMuerte(String causa) =>
      state = state.copyWith(causaMuerte: causa);

  Future<void> registrar(int ganadoId) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repository.registrarSalida(
        ganadoId: ganadoId,
        tipoEvento: state.tipoEvento,
        fechaEvento: state.fechaEvento,
        observaciones: state.observaciones.isEmpty ? null : state.observaciones,
        // Datos Venta
        tipoVenta: state.tipoEvento == SalidaTipoEvento.venta
            ? state.tipoVenta
            : null,
        precioTotal: state.tipoEvento == SalidaTipoEvento.venta
            ? state.precioTotal
            : null,
        pesoFinal: state.tipoEvento == SalidaTipoEvento.venta
            ? state.pesoFinal
            : null,
        precioPorKilo: state.tipoEvento == SalidaTipoEvento.venta
            ? state.precioPorKilo
            : null,
        comprador:
            state.tipoEvento == SalidaTipoEvento.venta &&
                state.comprador.isNotEmpty
            ? state.comprador
            : null,
        // Datos Muerte
        causaMuerte: state.tipoEvento == SalidaTipoEvento.muerte
            ? state.causaMuerte
            : null,
      );
      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e, st) {
      AppLogger.error(e, st, 'RegisterExit');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'No se pudo registrar la salida. Intenta de nuevo.',
      );
    }
  }
}

final registerExitProvider =
    StateNotifierProvider.autoDispose<RegisterExitNotifier, RegisterExitState>((
      ref,
    ) {
      return RegisterExitNotifier(ref.watch(ganadoRepositoryProvider));
    });
