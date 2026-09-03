import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/app_logger.dart';
import '../../data/ganado_repository_impl.dart';
import '../../domain/ganado_domain_constants.dart';
import '../../../home/presentation/providers/home_providers.dart';

class AddGanadoState {
  final int? id;
  final String numeroArete;
  final String? numeroAreteError;
  final String apodo;
  final String sexo;
  final String? sexoError;
  final String tipo;
  final String? tipoError;
  final String color;
  final String? colorError;
  final String raza;
  final DateTime? fechaNacimiento;
  final String estado;
  final String? imagenPath;
  final String notas;

  // NUEVO: Aretes Físicos
  final bool tieneAreteBoton; // Izquierdo
  final bool tieneAreteBandera; // Derecho

  // MADRE
  final bool mostrarSelectorMadre;
  final int? madreId;
  final GanadoData? madreSeleccionada;
  final List<GanadoData> vacasDisponibles;

  // PADRE
  final int? padreId;
  final GanadoData? padreSeleccionado;
  final String padreNombreExterno;
  final List<GanadoData> torosDisponibles;

  final bool isLoading;
  final bool canSave;
  final String? errorMessage;
  final bool saveSuccess;

  const AddGanadoState({
    this.id,
    this.numeroArete = '',
    this.numeroAreteError,
    this.apodo = '',
    this.sexo = '',
    this.sexoError,
    this.tipo = '',
    this.tipoError,
    this.color = '',
    this.colorError,
    this.raza = '',
    this.fechaNacimiento,
    this.estado = GanadoEstado.activo,
    this.imagenPath,
    this.notas = '',

    // Inicializamos en falso
    this.tieneAreteBoton = false,
    this.tieneAreteBandera = false,

    this.mostrarSelectorMadre = false,
    this.madreId,
    this.madreSeleccionada,
    this.vacasDisponibles = const [],

    this.padreId,
    this.padreSeleccionado,
    this.padreNombreExterno = '',
    this.torosDisponibles = const [],

    this.isLoading = false,
    this.canSave = false,
    this.errorMessage,
    this.saveSuccess = false,
  });

  AddGanadoState copyWith({
    int? id,
    String? numeroArete,
    String? numeroAreteError,
    String? apodo,
    String? sexo,
    String? sexoError,
    String? tipo,
    String? tipoError,
    String? color,
    String? colorError,
    String? raza,
    DateTime? fechaNacimiento,
    String? estado,
    String? imagenPath,
    String? notas,

    bool? tieneAreteBoton,
    bool? tieneAreteBandera,

    bool? mostrarSelectorMadre,
    int? madreId,
    GanadoData? madreSeleccionada,
    List<GanadoData>? vacasDisponibles,

    int? padreId,
    GanadoData? padreSeleccionado,
    String? padreNombreExterno,
    List<GanadoData>? torosDisponibles,

    bool? isLoading,
    bool? canSave,
    String? errorMessage,
    bool? saveSuccess,
  }) {
    return AddGanadoState(
      id: id ?? this.id,
      numeroArete: numeroArete ?? this.numeroArete,
      numeroAreteError: numeroAreteError, // Si viene null, se quita el error
      apodo: apodo ?? this.apodo,
      sexo: sexo ?? this.sexo,
      sexoError: sexoError,
      tipo: tipo ?? this.tipo,
      tipoError: tipoError,
      color: color ?? this.color,
      colorError: colorError,
      raza: raza ?? this.raza,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      estado: estado ?? this.estado,
      imagenPath: imagenPath ?? this.imagenPath,
      notas: notas ?? this.notas,

      tieneAreteBoton: tieneAreteBoton ?? this.tieneAreteBoton,
      tieneAreteBandera: tieneAreteBandera ?? this.tieneAreteBandera,

      mostrarSelectorMadre: mostrarSelectorMadre ?? this.mostrarSelectorMadre,
      madreId: madreId ?? this.madreId,
      madreSeleccionada: madreSeleccionada ?? this.madreSeleccionada,
      vacasDisponibles: vacasDisponibles ?? this.vacasDisponibles,

      padreId: padreId ?? this.padreId,
      padreSeleccionado: padreSeleccionado ?? this.padreSeleccionado,
      padreNombreExterno: padreNombreExterno ?? this.padreNombreExterno,
      torosDisponibles: torosDisponibles ?? this.torosDisponibles,

      isLoading: isLoading ?? this.isLoading,
      canSave: canSave ?? this.canSave,
      errorMessage: errorMessage,
      saveSuccess: saveSuccess ?? this.saveSuccess,
    );
  }
}

class AddGanadoNotifier extends StateNotifier<AddGanadoState> {
  final GanadoRepository _repository;

  AddGanadoNotifier(this._repository) : super(const AddGanadoState()) {
    _loadPadresDisponibles();
  }

  void loadForEdit(GanadoData ganado) {
    GanadoData? madreFound;
    GanadoData? padreFound;

    if (ganado.madreId != null && state.vacasDisponibles.isNotEmpty) {
      try {
        madreFound = state.vacasDisponibles.firstWhere(
          (v) => v.id == ganado.madreId,
        );
      } catch (_) {
        // Mother not in available list (deleted/sold) — leave null.
      }
    }

    if (ganado.padreId != null && state.torosDisponibles.isNotEmpty) {
      try {
        padreFound = state.torosDisponibles.firstWhere(
          (t) => t.id == ganado.padreId,
        );
      } catch (_) {
        // Father not in available list (deleted/sold) — leave null.
      }
    }

    state = state.copyWith(
      id: ganado.id,
      numeroArete: ganado.numeroArete ?? '', // Manejo de nulo
      apodo: ganado.nombre ?? '',
      sexo: ganado.sexo,
      tipo: ganado.tipo,
      color: ganado.color ?? '',
      raza: ganado.raza ?? '',
      fechaNacimiento: ganado.fechaNacimiento,
      estado: ganado.estado,
      imagenPath: ganado.imagenUrl,
      notas: ganado.notas ?? '',

      // Cargamos los aretes físicos (asegúrate de haber corrido build_runner)
      tieneAreteBoton: ganado.areteBoton,
      tieneAreteBandera: ganado.areteBandera,

      madreId: ganado.madreId,
      madreSeleccionada: madreFound,

      padreId: ganado.padreId,
      padreSeleccionado: padreFound,
      padreNombreExterno: ganado.padreNombre ?? '',
    );

    if (['becerro', 'becerra', 'torito'].contains(ganado.tipo)) {
      state = state.copyWith(mostrarSelectorMadre: true);
    }
    _checkCanSave();
  }

  void _loadPadresDisponibles() async {
    try {
      final vacas = await _repository.getVacasActivas().first;
      final toros = await _repository.getTorosActivos().first;

      GanadoData? currentMadre = state.madreSeleccionada;
      if (state.madreId != null && currentMadre == null) {
        try {
          currentMadre = vacas.firstWhere((v) => v.id == state.madreId);
        } catch (_) {
          // Mother no longer active — leave null.
        }
      }

      GanadoData? currentPadre = state.padreSeleccionado;
      if (state.padreId != null && currentPadre == null) {
        try {
          currentPadre = toros.firstWhere((t) => t.id == state.padreId);
        } catch (_) {
          // Father no longer active — leave null.
        }
      }

      state = state.copyWith(
        vacasDisponibles: vacas,
        madreSeleccionada: currentMadre,
        torosDisponibles: toros,
        padreSeleccionado: currentPadre,
      );
    } catch (e, st) {
      AppLogger.error(e, st, 'AddGanado.cargarPadres');
      state = state.copyWith(
        errorMessage: 'No se pudieron cargar las opciones de madre y padre.',
      );
    }
  }

  void updateNumeroArete(String value) {
    state = state.copyWith(numeroArete: value);
    // Ya no validamos requerimiento, solo actualizamos
    _checkCanSave();
  }

  // Eliminado _validateArete() antiguo o simplificado

  void updateApodo(String value) => state = state.copyWith(apodo: value);

  void updateSexo(String value) {
    state = state.copyWith(sexo: value, tipo: '');
    _checkCanSave();
  }

  void updateTipo(String value) {
    final esCria = ['becerro', 'becerra', 'torito'].contains(value);
    state = state.copyWith(tipo: value, mostrarSelectorMadre: esCria);
    _checkCanSave();
  }

  void updateColor(String value) {
    state = state.copyWith(
      color: value,
      colorError: value.isEmpty ? 'Requerido' : null,
    );
    _checkCanSave();
  }

  void updateRaza(String value) => state = state.copyWith(raza: value);

  void updateFechaNacimiento(DateTime date) =>
      state = state.copyWith(fechaNacimiento: date);
  void updateEstado(String value) => state = state.copyWith(estado: value);
  void updateImagen(String path) => state = state.copyWith(imagenPath: path);

  // MÉTODOS TOGGLE ARETES
  void toggleAreteBoton() =>
      state = state.copyWith(tieneAreteBoton: !state.tieneAreteBoton);
  void toggleAreteBandera() =>
      state = state.copyWith(tieneAreteBandera: !state.tieneAreteBandera);

  void selectMadre(GanadoData? madre) {
    state = state.copyWith(madreSeleccionada: madre, madreId: madre?.id);
  }

  void selectPadre(GanadoData? padre) {
    state = state.copyWith(
      padreSeleccionado: padre,
      padreId: padre?.id,
      padreNombreExterno: '',
    );
  }

  void updatePadreNombreExterno(String nombre) {
    state = state.copyWith(
      padreNombreExterno: nombre,
    );
  }

  void _checkCanSave() {
    // CAMBIO: Ya no requerimos arete para nadie
    final canSave =
        state.sexo.isNotEmpty &&
        state.tipo.isNotEmpty &&
        state.color.isNotEmpty;
    state = state.copyWith(canSave: canSave);
  }

  Future<void> saveGanado() async {
    if (!state.canSave) return;
    state = state.copyWith(isLoading: true);

    try {
      // 1. VALIDACIÓN ASÍNCRONA DE UNICIDAD DE ARETE (Solo si escribió algo)
      if (state.numeroArete.isNotEmpty) {
        final existing = await _repository.getGanadoByArete(state.numeroArete);
        if (existing != null && existing.id != state.id) {
          state = state.copyWith(
            isLoading: false,
            numeroAreteError: 'Este número de arete ya existe',
          );
          return;
        }
      }

      // 2. GUARDAR
      await _repository.saveGanado(
        id: state.id,
        // Enviar null si está vacío para cumplir con la nueva estructura
        numeroArete: state.numeroArete.isEmpty ? null : state.numeroArete,
        nombre: state.apodo.isEmpty ? null : state.apodo,
        sexo: state.sexo,
        tipo: state.tipo,
        estado: state.estado,

        madreId: state.madreId,
        padreId: state.padreId,
        padreNombre: state.padreNombreExterno.isEmpty
            ? null
            : state.padreNombreExterno,

        color: state.color,
        raza: state.raza.isEmpty ? null : state.raza,
        fechaNacimiento: state.fechaNacimiento,
        imagenUrl: state.imagenPath,
        notas: state.notas.isNotEmpty ? state.notas : null,

        // Guardamos los aretes visuales
        areteBoton: state.tieneAreteBoton,
        areteBandera: state.tieneAreteBandera,
      );

      await _repository.promoverSiBecerra(state.madreId);

      state = state.copyWith(isLoading: false, saveSuccess: true);
    } catch (e, st) {
      AppLogger.error(e, st, 'AddGanado.guardar');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error al guardar: ${e.toString()}',
      );
    }
  }
}

final addGanadoProvider =
    StateNotifierProvider.autoDispose<AddGanadoNotifier, AddGanadoState>((ref) {
      final repository = ref.watch(ganadoRepositoryProvider);
      return AddGanadoNotifier(repository);
    });
