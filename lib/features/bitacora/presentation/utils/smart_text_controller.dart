import 'package:flutter/material.dart';

/// Un controlador especial que pinta de azul los patrones @{id|nombre}
class SmartTextController extends TextEditingController {

  // Expresión regular para encontrar nuestros tags: @{123|Lola}
  static final RegExp _tagRegex = RegExp(r'@\{(\d+)\|([^}]+)\}');

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final List<InlineSpan> children = [];
    final text = value.text;

    // Si no hay texto, retornar normal
    if (text.isEmpty) {
      return TextSpan(style: style, text: text);
    }

    // Dividir el texto buscando los matches
    int currentIndex = 0;
    final matches = _tagRegex.allMatches(text);

    for (final match in matches) {
      // 1. Texto normal antes del tag
      if (match.start > currentIndex) {
        children.add(TextSpan(
          text: text.substring(currentIndex, match.start),
          style: style,
        ));
      }

      // 2. El Tag (El nombre del animal)
      // match.group(0) es todo el string @{1|Lola}
      // match.group(1) es el ID
      // match.group(2) es el Nombre

      // NOTA: En el modo edición, mostramos el tag completo pero coloreado
      // para que el usuario pueda borrarlo si quiere.
      children.add(TextSpan(
        text: match.group(0),
        style: style?.copyWith(
            color: Colors.blue[800],
            fontWeight: FontWeight.bold,
            backgroundColor: Colors.blue.withValues(alpha: 0.1)
        ),
      ));

      currentIndex = match.end;
    }

    // 3. Texto restante
    if (currentIndex < text.length) {
      children.add(TextSpan(
        text: text.substring(currentIndex),
        style: style,
      ));
    }

    return TextSpan(style: style, children: children);
  }
}