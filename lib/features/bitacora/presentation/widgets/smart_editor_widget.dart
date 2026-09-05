import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../utils/smart_text_controller.dart';
import '../../../../core/database/app_database.dart';
import '../../../ganado/presentation/providers/ganado_providers.dart';
import '../../../ganado/domain/ganado_extensions.dart';
import 'dart:io' as io;

class SmartEditorWidget extends ConsumerStatefulWidget {
  final SmartTextController controller;
  final FocusNode focusNode;

  const SmartEditorWidget({
    super.key,
    required this.controller,
    required this.focusNode,
  });

  @override
  ConsumerState<SmartEditorWidget> createState() => _SmartEditorWidgetState();
}

class _SmartEditorWidgetState extends ConsumerState<SmartEditorWidget> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  List<GanadoData> _suggestions = [];
  static const _articleKeywords = {
    'el',
    'la',
    'los',
    'las',
    'un',
    'una',
    'unos',
    'unas',
  };
  static const _typeKeywords = {'vaca', 'vacas', 'toro', 'toros'};

  // Para saber qué tipo de filtro estamos aplicando (para la lógica de la coma)
  String? _lastContextType; // 'hembra', 'macho', 'toro', 'vaca', etc.

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _removeOverlay();
    super.dispose();
  }

  void _onTextChanged() {
    final text = widget.controller.text;
    final selection = widget.controller.selection;

    if (!selection.isValid || selection.start < 0) {
      _removeOverlay();
      return;
    }

    // 1. Detectar si acabamos de escribir una coma y espacio ", "
    //    Esto activa el modo "Multi-selección" basado en lo último seleccionado.
    if (selection.start >= 2) {
      final lastTwo = text.substring(selection.start - 2, selection.start);
      if (lastTwo == ', ') {
        _checkPreviousTagAndSuggest();
        return; // Salimos para no interferir con la lógica normal
      }
    }

    if (_trySuggestAfterTrailingSeparator(text, selection.start)) {
      return;
    }

    // 2. Obtener la palabra actual
    int start = selection.start;
    while (start > 0 &&
        text[start - 1] != ' ' &&
        text[start - 1] != '\n' &&
        text[start - 1] != ',') {
      start--;
    }

    // Palabra limpia (sin espacios ni comas)
    final currentWord = text
        .substring(start, selection.start)
        .toLowerCase()
        .trim();

    // 3. Reglas de activación
    // Activamos con 2 letras o si es una palabra clave corta como "el" o "la"
    if (currentWord.length >= 2 || _articleKeywords.contains(currentWord)) {
      _analyzeAndSearch(currentWord);
    } else {
      _removeOverlay();
    }
  }

  bool _trySuggestAfterTrailingSeparator(String text, int cursorPos) {
    if (cursorPos <= 0) return false;
    final prevChar = text[cursorPos - 1];
    if (prevChar != ' ' && prevChar != ',') return false;

    final prevWord = _extractPreviousWord(text, cursorPos - 1).toLowerCase();
    if (prevWord.isEmpty) return false;

    if (_articleKeywords.contains(prevWord)) {
      _analyzeAndSearch(prevWord);
      return true;
    }
    if (_typeKeywords.contains(prevWord) ||
        prevWord.startsWith('vac') ||
        prevWord.startsWith('tor') ||
        prevWord.startsWith('becerr')) {
      _analyzeAndSearch(prevWord);
      return true;
    }
    return false;
  }

  String _extractPreviousWord(String text, int indexBeforeCursor) {
    int i = indexBeforeCursor;
    while (i >= 0 && (text[i] == ' ' || text[i] == ',' || text[i] == '\n')) {
      i--;
    }
    if (i < 0) return '';

    final end = i + 1;
    while (i >= 0 && text[i] != ' ' && text[i] != ',' && text[i] != '\n') {
      i--;
    }
    return text.substring(i + 1, end).trim();
  }

  /// Lógica cuando se pone una coma: Busca el tag anterior para repetir sugerencias
  void _checkPreviousTagAndSuggest() {
    final text = widget.controller.text;
    final cursorPos = widget.controller.selection.start;

    // Buscar hacia atrás el último cierre de tag '}'
    // Texto ej: "... @{1|Lola}, "
    int i = cursorPos - 1;
    while (i >= 0 && (text[i] == ' ' || text[i] == ',')) {
      i--;
    }

    if (i >= 0 && text[i] == '}') {
      // Parece que hay un tag antes. Vamos a ver cuál era su contexto.
      // Si _lastContextType tiene valor (ej. 'hembra'), volvemos a mostrar sugerencias de ese tipo
      if (_lastContextType != null) {
        _filterAndShow('', forceContext: _lastContextType);
      }
    }
  }

  void _analyzeAndSearch(String query) {
    String? contextType;

    // --- REGLAS DE CONTEXTO ---

    // 1. MACHOS
    if (['el', 'los', 'un', 'unos'].contains(query)) {
      contextType = 'macho';
    }
    // 2. HEMBRAS
    else if (['la', 'las', 'una', 'unas'].contains(query)) {
      contextType = 'hembra';
    }
    // 3. ESPECÍFICOS (Detecta si empieza con 'vac', 'tor', 'bec')
    else if (query.startsWith('vac')) {
      contextType = 'vaca';
    } else if (query.startsWith('tor')) {
      contextType = 'toro';
    } else if (query.startsWith('becerr')) {
      contextType = 'cria';
    } // Becerro o Becerra

    _lastContextType = contextType; // Guardamos para el futuro (comas)
    _filterAndShow(query, forceContext: contextType);
  }

  void _filterAndShow(String query, {String? forceContext}) {
    final allGanado = ref.read(allGanadoProvider).value ?? [];

    final matches = allGanado
        .where((g) {
          // A. FILTRO POR CONTEXTO (Si existe)
          if (forceContext != null) {
            if (forceContext == 'macho') {
              if (g.sexo != 'macho') return false;
            } else if (forceContext == 'hembra') {
              if (g.sexo != 'hembra') return false;
            } else if (forceContext == 'vaca') {
              if (g.tipo != 'vaca') return false;
            } else if (forceContext == 'toro') {
              if (g.tipo != 'toro') return false;
            } else if (forceContext == 'cria') {
              if (!['becerro', 'becerra', 'torito'].contains(g.tipo)) {
                return false;
              }
            }
            // Si hay contexto forzado (ej. "la"), mostramos todas las hembras,
            // no filtramos por nombre todavía a menos que el usuario siga escribiendo.
            // Pero aquí 'query' es "la", así que no coincide con el nombre.
            // TRUCO: Si el query es una palabra clave, ignoramos el filtro de nombre.
            if (_articleKeywords.contains(query)) {
              return true;
            }
            // Si es "vac", queremos que coincida el tipo, no necesariamente el nombre
            if (query.startsWith('vac') && g.tipo == 'vaca') return true;
            if (query.startsWith('tor') && g.tipo == 'toro') return true;
          }

          // B. FILTRO NORMAL (Por Nombre o Arete)
          // Si no hay contexto, o si el usuario escribe un nombre específico
          return g.searchText.contains(query);
        })
        .take(8)
        .toList();

    if (matches.isNotEmpty) {
      _suggestions = matches;
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  void _insertTag(GanadoData animal) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;

    // Encontrar inicio de la palabra actual
    int start = selection.start;
    while (start > 0 &&
        text[start - 1] != ' ' &&
        text[start - 1] != '\n' &&
        text[start - 1] != ',') {
      start--;
    }

    final currentWord = text.substring(start, selection.start).toLowerCase();

    // --- LÓGICA DE REEMPLAZO INTELIGENTE ---
    String textToInsert;
    final tag =
        "@{${animal.id}|${animal.nombre ?? animal.numeroArete ?? 'Animal'}}";

    // CASO 1: Escribió prefijo del tipo (ej: "vac" -> "vaca Lola")
    if (animal.tipo.startsWith(currentWord) && currentWord.length >= 3) {
      // Reemplazamos "vac" por "vaca @{Lola}"
      textToInsert = '${animal.tipo} $tag';
    }
    // CASO 2: Artículos (ej: "la" -> "la @{Lola}")
    else if (_articleKeywords.contains(currentWord)) {
      // Mantenemos el artículo y agregamos el tag
      // El usuario pidió: "la vaca lola".
      // Si seleccionamos, podemos inyectar el tipo también para ser más proactivos:
      // textToInsert = "$currentWord ${animal.tipo} $tag"; <--- Opción muy verbosa
      // Mejor dejemos solo el tag para ser más flexibles, o la regla exacta del usuario:

      // Regla usuario: "la" muestra hembras. Al seleccionar, queda "la @{Lola}" (simple)
      // O si prefiere "la vaca @{Lola}", descomenta la siguiente línea:
      // textToInsert = "$currentWord ${animal.tipo} $tag";

      textToInsert = '$currentWord $tag';
    }
    // CASO 3: Reemplazo normal (ej: "Lo" -> "@{Lola}")
    else {
      textToInsert = tag;
    }

    // Agregar espacio al final si no hay coma cerca
    textToInsert += ' ';

    final newText = text.replaceRange(start, selection.start, textToInsert);

    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + textToInsert.length),
    );

    _removeOverlay();
  }

  void _showOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
      return;
    }

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          width: 260,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: const Offset(0, 30),
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(AppRadius.md),
              color: Colors.white,
              shadowColor: Colors.black26,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 250),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shrinkWrap: true,
                  itemCount: _suggestions.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 60),
                  itemBuilder: (context, index) {
                    final animal = _suggestions[index];
                    return ListTile(
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.border,
                        backgroundImage: animal.imagenUrl != null
                            ? FileImage(io.File(animal.imagenUrl!))
                            : null,
                        child: animal.imagenUrl == null
                            ? Text(
                                animal.tipo[0].toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        animal.nombre ?? animal.numeroArete ?? 'S/N',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        "${animal.tipo} • ${animal.numeroArete ?? ''}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      trailing: _lastContextType != null
                          ? const Icon(
                              Icons.add_circle_outline,
                              size: 18,
                              color: AppColors.accent,
                            )
                          : null,
                      onTap: () => _insertTag(animal),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        maxLines: null,
        maxLength: 500,
        keyboardType: TextInputType.multiline,
        style: const TextStyle(fontSize: 16, height: 1.5),
        decoration: const InputDecoration(
          hintText:
              "Escribe aquí... (Prueba 'la', 'el', 'vac', o usa comas para listas)",
          hintStyle: TextStyle(color: AppColors.textMuted),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(8),
          counterText: '',
        ),
      ),
    );
  }
}
