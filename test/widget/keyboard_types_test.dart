import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// Static analysis tests that verify numeric input fields use the correct
/// keyboard type so users see a number pad instead of a text keyboard.
///
/// This approach reads source files directly because the form screens require
/// Riverpod providers, GoRouter, and database context that make isolated
/// widget tests impractical.
void main() {
  /// Helper: reads a Dart source file and extracts TextFormField/TextField
  /// blocks with surrounding context (30 lines) to check keyboardType.
  List<_FieldBlock> extractFieldBlocks(String filePath) {
    final file = File(filePath);
    if (!file.existsSync()) fail('File not found: $filePath');
    final lines = file.readAsLinesSync();
    final blocks = <_FieldBlock>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.contains('TextFormField(') || line.contains('TextField(')) {
        // Grab up to 15 lines after the declaration to capture properties
        // without bleeding into adjacent field declarations
        final blockEnd = (i + 15).clamp(0, lines.length);
        final blockLines = lines.sublist(i, blockEnd).join('\n');
        blocks.add(_FieldBlock(
          lineNumber: i + 1,
          content: blockLines,
        ));
      }
    }
    return blocks;
  }

  /// Helper: checks if a field block contains a specific keyboardType
  bool hasKeyboardType(String block, String type) {
    return block.contains(type);
  }

  bool hasAnyNumericKeyboard(String block) {
    return block.contains('TextInputType.number') ||
        block.contains('numberWithOptions');
  }

  bool hasDecimalKeyboard(String block) {
    // Handle multi-line: numberWithOptions(\n  decimal: true,\n)
    return block.contains('numberWithOptions(decimal: true)') ||
        (block.contains('numberWithOptions') && block.contains('decimal: true'));
  }

  // ── Base path ──
  const base = 'lib/features';

  group('Ganado — keyboard types', () {
    test('arete field uses numeric keyboard (add screen)', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/widgets/add_ganado_basic_fields.dart',
      );
      final areteBlock = blocks.firstWhere(
        (b) => b.content.contains('Arete') || b.content.contains('arete'),
        orElse: () => fail('No arete field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(areteBlock.content),
        isTrue,
        reason:
            'Arete field at line ${areteBlock.lineNumber} must use numeric keyboard',
      );
    });

    test('arete field uses numeric keyboard (edit screen)', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/screens/edit_ganado_screen.dart',
      );
      final areteBlock = blocks.firstWhere(
        (b) => b.content.contains('Arete') || b.content.contains('arete'),
        orElse: () => fail('No arete field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(areteBlock.content),
        isTrue,
        reason:
            'Arete field at line ${areteBlock.lineNumber} must use numeric keyboard',
      );
    });

    test('apodo field does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/widgets/add_ganado_basic_fields.dart',
      );
      final apodoBlock = blocks.firstWhere(
        (b) =>
            b.content.contains('Apodo') ||
            b.content.contains('updateApodo'),
        orElse: () => fail('No apodo field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(apodoBlock.content),
        isFalse,
        reason: 'Apodo is text, should not have numeric keyboard',
      );
    });

    test('peso field uses decimal keyboard (weight history widget)', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/widgets/weight_history_widget.dart',
      );
      final pesoBlock = blocks.firstWhere(
        (b) => b.content.contains('pesoCtrl') || b.content.contains('Peso'),
        orElse: () => fail('No peso field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(pesoBlock.content),
        isTrue,
        reason:
            'Peso field at line ${pesoBlock.lineNumber} must use decimal keyboard',
      );
    });

    test('peso field uses decimal keyboard (weight chart screen)', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/screens/weight_chart_screen.dart',
      );
      final pesoBlock = blocks.firstWhere(
        (b) => b.content.contains('pesoCtrl') || b.content.contains('Peso'),
        orElse: () => fail('No peso field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(pesoBlock.content),
        isTrue,
        reason:
            'Peso field at line ${pesoBlock.lineNumber} must use decimal keyboard',
      );
    });

    test('peso field uses decimal keyboard (pesaje rapido screen)', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/screens/pesaje_rapido_screen.dart',
      );
      final pesoBlock = blocks.firstWhere(
        (b) =>
            b.content.contains('_pesoController') ||
            b.content.contains('Peso'),
        orElse: () => fail('No peso field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(pesoBlock.content),
        isTrue,
        reason:
            'Peso field at line ${pesoBlock.lineNumber} must use decimal keyboard',
      );
    });

    test('peso field uses decimal keyboard (quick actions sheet)', () {
      final blocks = extractFieldBlocks(
        '$base/home/presentation/widgets/quick_actions_sheet.dart',
      );
      final pesoBlock = blocks.firstWhere(
        (b) => b.content.contains('_pesoCtrl') || b.content.contains('Peso'),
        orElse: () => fail('No peso field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(pesoBlock.content),
        isTrue,
        reason:
            'Peso field at line ${pesoBlock.lineNumber} must use decimal keyboard',
      );
    });
  });

  group('Register exit — keyboard types', () {
    test('peso final uses decimal keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/screens/register_exit_screen.dart',
      );
      final pesoBlock = blocks.firstWhere(
        (b) => b.content.contains('Peso Final'),
        orElse: () => fail('No Peso Final field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(pesoBlock.content),
        isTrue,
        reason:
            'Peso Final at line ${pesoBlock.lineNumber} must allow decimals (e.g., 450.5 kg)',
      );
    });

    test('precio por kg uses decimal keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/screens/register_exit_screen.dart',
      );
      final precioBlock = blocks.firstWhere(
        (b) => b.content.contains('Precio / Kg'),
        orElse: () => fail('No Precio/Kg field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(precioBlock.content),
        isTrue,
        reason:
            'Precio/Kg at line ${precioBlock.lineNumber} must allow decimals (e.g., \$32.50)',
      );
    });

    test('precio total uses decimal keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/screens/register_exit_screen.dart',
      );
      final precioBlock = blocks.firstWhere(
        (b) => b.content.contains('Precio Total de Venta'),
        orElse: () => fail('No Precio Total field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(precioBlock.content),
        isTrue,
        reason:
            'Precio Total at line ${precioBlock.lineNumber} must allow decimals',
      );
    });

    test('comprador field does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/screens/register_exit_screen.dart',
      );
      final compradorBlock = blocks.firstWhere(
        (b) => b.content.contains('Comprador'),
        orElse: () => fail('No Comprador field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(compradorBlock.content),
        isFalse,
        reason: 'Comprador is a name, should not have numeric keyboard',
      );
    });

    test('observaciones field does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/ganado/presentation/screens/register_exit_screen.dart',
      );
      final obsBlock = blocks.firstWhere(
        (b) => b.content.contains('Observaciones'),
        orElse: () => fail('No Observaciones field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(obsBlock.content),
        isFalse,
        reason: 'Observaciones is text, should not have numeric keyboard',
      );
    });
  });

  group('Finanzas — keyboard types', () {
    test('monto uses decimal keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/finanzas/presentation/screens/add_movimiento_screen.dart',
      );
      final montoBlock = blocks.firstWhere(
        (b) =>
            b.content.contains('_montoCtrl') || b.content.contains('Monto'),
        orElse: () => fail('No monto field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(montoBlock.content),
        isTrue,
        reason:
            'Monto at line ${montoBlock.lineNumber} must use decimal keyboard',
      );
    });

    test('descripcion does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/finanzas/presentation/screens/add_movimiento_screen.dart',
      );
      final descBlock = blocks.firstWhere(
        (b) =>
            b.content.contains('_descripcionCtrl') ||
            b.content.contains('Descripcion'),
        orElse: () => fail('No descripcion field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(descBlock.content),
        isFalse,
        reason: 'Descripcion is text, should not have numeric keyboard',
      );
    });

    test('proveedor/comprador does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/finanzas/presentation/screens/add_movimiento_screen.dart',
      );
      final provBlock = blocks.firstWhere(
        (b) => b.content.contains('_proveedorCtrl'),
        orElse: () => fail('No proveedor field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(provBlock.content),
        isFalse,
        reason: 'Proveedor is text, should not have numeric keyboard',
      );
    });
  });

  group('Salud — keyboard types', () {
    test('dosis uses decimal keyboard (individual)', () {
      final blocks = extractFieldBlocks(
        '$base/salud/presentation/screens/add_health_event_screen.dart',
      );
      final dosisBlock = blocks.firstWhere(
        (b) =>
            b.content.contains('_dosisCtrl') || b.content.contains('Dosis'),
        orElse: () => fail('No dosis field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(dosisBlock.content),
        isTrue,
        reason:
            'Dosis at line ${dosisBlock.lineNumber} must use decimal keyboard',
      );
    });

    test('dosis uses decimal keyboard (batch/lote)', () {
      final blocks = extractFieldBlocks(
        '$base/salud/presentation/screens/batch_health_event_screen.dart',
      );
      final dosisBlock = blocks.firstWhere(
        (b) =>
            b.content.contains('_dosisCtrl') || b.content.contains('Dosis'),
        orElse: () => fail('No dosis field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(dosisBlock.content),
        isTrue,
        reason:
            'Dosis at line ${dosisBlock.lineNumber} must use decimal keyboard',
      );
    });

    test('dosis uses decimal keyboard (vaccine list edit)', () {
      final blocks = extractFieldBlocks(
        '$base/salud/presentation/screens/vaccine_list_screen.dart',
      );
      final dosisBlock = blocks.firstWhere(
        (b) => b.content.contains('dosisCtrl'),
        orElse: () => fail('No dosis field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(dosisBlock.content),
        isTrue,
        reason:
            'Dosis at line ${dosisBlock.lineNumber} must use decimal keyboard',
      );
    });

    test('observaciones does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/salud/presentation/screens/add_health_event_screen.dart',
      );
      final obsBlock = blocks.firstWhere(
        (b) => b.content.contains('_obsCtrl') || b.content.contains('Notas'),
        orElse: () => fail('No observaciones field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(obsBlock.content),
        isFalse,
        reason: 'Observaciones is text, should not have numeric keyboard',
      );
    });
  });

  group('Produccion — keyboard types', () {
    test('litros uses decimal keyboard (production widget)', () {
      final blocks = extractFieldBlocks(
        '$base/produccion/presentation/widgets/milk_production_widget.dart',
      );
      final litrosBlocks = blocks.where(
        (b) => b.content.contains('litrosCtrl'),
      );
      expect(litrosBlocks, isNotEmpty, reason: 'No litros field found');
      for (final block in litrosBlocks) {
        expect(
          hasDecimalKeyboard(block.content),
          isTrue,
          reason:
              'Litros at line ${block.lineNumber} must use decimal keyboard',
        );
      }
    });

    test('litros uses decimal keyboard (milk chart screen)', () {
      final blocks = extractFieldBlocks(
        '$base/produccion/presentation/screens/milk_chart_screen.dart',
      );
      final litrosBlock = blocks.firstWhere(
        (b) => b.content.contains('litrosCtrl'),
        orElse: () => fail('No litros field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(litrosBlock.content),
        isTrue,
        reason:
            'Litros at line ${litrosBlock.lineNumber} must use decimal keyboard',
      );
    });
  });

  group('Lotes — keyboard types', () {
    test('superficie uses decimal keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/lotes/presentation/screens/potreros_screen.dart',
      );
      final superficieBlock = blocks.firstWhere(
        (b) => b.content.contains('_superficieCtrl'),
        orElse: () => fail('No superficie field found') as _FieldBlock,
      );
      expect(
        hasDecimalKeyboard(superficieBlock.content),
        isTrue,
        reason:
            'Superficie at line ${superficieBlock.lineNumber} must use decimal keyboard',
      );
    });

    test('capacidad uses integer numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/lotes/presentation/screens/potreros_screen.dart',
      );
      final capacidadBlock = blocks.firstWhere(
        (b) => b.content.contains('_capacidadCtrl'),
        orElse: () => fail('No capacidad field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(capacidadBlock.content),
        isTrue,
        reason:
            'Capacidad at line ${capacidadBlock.lineNumber} must use numeric keyboard',
      );
    });

    test('nombre potrero does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/lotes/presentation/screens/potreros_screen.dart',
      );
      final nombreBlock = blocks.firstWhere(
        (b) => b.content.contains('_nombreCtrl'),
        orElse: () => fail('No nombre field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(nombreBlock.content),
        isFalse,
        reason: 'Nombre is text, should not have numeric keyboard',
      );
    });

    test('nombre lote does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/lotes/presentation/screens/add_edit_lote_screen.dart',
      );
      final nombreBlock = blocks.firstWhere(
        (b) => b.content.contains('_nombreCtrl'),
        orElse: () => fail('No nombre field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(nombreBlock.content),
        isFalse,
        reason: 'Nombre lote is text, should not have numeric keyboard',
      );
    });
  });

  group('Bitacora — keyboard types', () {
    test('editor uses multiline keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/bitacora/presentation/widgets/smart_editor_widget.dart',
      );
      final editorBlock = blocks.firstWhere(
        (b) => b.content.contains('multiline') || b.content.contains('maxLines'),
        orElse: () => fail('No editor field found') as _FieldBlock,
      );
      expect(
        editorBlock.content.contains('TextInputType.multiline'),
        isTrue,
        reason: 'Editor must use multiline keyboard for long text',
      );
    });
  });

  group('Reproduccion — keyboard types', () {
    test('observaciones does NOT use numeric keyboard', () {
      final blocks = extractFieldBlocks(
        '$base/reproduccion/presentation/screens/add_reproduccion_event_screen.dart',
      );
      final obsBlock = blocks.firstWhere(
        (b) =>
            b.content.contains('_observacionesCtrl') ||
            b.content.contains('Notas adicionales'),
        orElse: () => fail('No observaciones field found') as _FieldBlock,
      );
      expect(
        hasAnyNumericKeyboard(obsBlock.content),
        isFalse,
        reason: 'Observaciones is text, should not have numeric keyboard',
      );
    });
  });

  group('Global — no numeric field missing keyboardType', () {
    test('every field with numeric validator has numeric keyboardType', () {
      final numericFiles = [
        '$base/ganado/presentation/widgets/add_ganado_basic_fields.dart',
        '$base/ganado/presentation/screens/edit_ganado_screen.dart',
        '$base/ganado/presentation/screens/register_exit_screen.dart',
        '$base/ganado/presentation/widgets/weight_history_widget.dart',
        '$base/ganado/presentation/screens/weight_chart_screen.dart',
        '$base/ganado/presentation/screens/pesaje_rapido_screen.dart',
        '$base/finanzas/presentation/screens/add_movimiento_screen.dart',
        '$base/salud/presentation/screens/add_health_event_screen.dart',
        '$base/salud/presentation/screens/batch_health_event_screen.dart',
        '$base/salud/presentation/screens/vaccine_list_screen.dart',
        '$base/produccion/presentation/widgets/milk_production_widget.dart',
        '$base/produccion/presentation/screens/milk_chart_screen.dart',
        '$base/lotes/presentation/screens/potreros_screen.dart',
        '$base/home/presentation/widgets/quick_actions_sheet.dart',
      ];

      final issues = <String>[];

      for (final filePath in numericFiles) {
        final file = File(filePath);
        if (!file.existsSync()) continue;
        final blocks = extractFieldBlocks(filePath);
        for (final block in blocks) {
          // If the field uses double.tryParse or int.tryParse in its validator
          // or has a numeric controller name (peso, litros, monto, precio,
          // dosis, superficie, capacidad), it should have numeric keyboard
          final isNumericField = block.content.contains('double.tryParse') ||
              block.content.contains('int.tryParse') ||
              block.content.contains('FilteringTextInputFormatter.digitsOnly') ||
              block.content.contains('RegExp(r');

          if (isNumericField && !hasAnyNumericKeyboard(block.content)) {
            issues.add(
              '$filePath:${block.lineNumber} — numeric field missing keyboardType',
            );
          }
        }
      }

      expect(
        issues,
        isEmpty,
        reason: 'Numeric fields without numeric keyboard:\n${issues.join('\n')}',
      );
    });
  });
}

class _FieldBlock {
  final int lineNumber;
  final String content;

  const _FieldBlock({required this.lineNumber, required this.content});
}
