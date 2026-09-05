import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../ganado/presentation/providers/ganado_providers.dart';
import 'animal_preview_modal.dart';

class BitacoraViewer extends ConsumerWidget {
  final String content;
  final TextStyle? style;

  const BitacoraViewer({super.key, required this.content, this.style});

  static final RegExp _tagRegex = RegExp(r'@\{(\d+)\|([^}]+)\}');
  static final RegExp _hiddenGroupRegex = RegExp(
    r'\[\[(ANIMALES_LOTE|ANIMALES_AGREGADOS|ANIMALES_PENDIENTES):([^\]]*)\]\]',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parsed = _extractHiddenGroups(content);
    final List<InlineSpan> spans = [];
    int currentIndex = 0;
    final matches = _tagRegex.allMatches(parsed.visibleContent);

    for (final match in matches) {
      // Texto normal
      if (match.start > currentIndex) {
        spans.add(
          TextSpan(
            text: parsed.visibleContent.substring(currentIndex, match.start),
            style:
                style ??
                const TextStyle(fontSize: 16, color: AppColors.textPrimary),
          ),
        );
      }

      // Tag Clickeable
      final idStr = match.group(1);
      final nameStr = match.group(2);
      final int? id = int.tryParse(idStr ?? '');

      spans.add(
        TextSpan(
          text: nameStr, // Solo mostramos el nombre, no el ID
          style: (style ?? const TextStyle(fontSize: 16)).copyWith(
            color: AppColors.tipoToro,
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline, // Opcional
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () async {
              await _openAnimalPreview(context, ref, id);
            },
        ),
      );

      currentIndex = match.end;
    }

    // Resto del texto
    if (currentIndex < parsed.visibleContent.length) {
      spans.add(
        TextSpan(
          text: parsed.visibleContent.substring(currentIndex),
          style:
              style ?? const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(text: TextSpan(children: spans)),
        if (parsed.hiddenGroups.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: parsed.hiddenGroups
                .map(
                  (group) => ActionChip(
                    onPressed: () => _openGroupSheet(context, ref, group),
                    avatar: const Icon(
                      Icons.groups_outlined,
                      size: 16,
                      color: Color(0xFF14532D),
                    ),
                    label: Text(
                      '${group.label} (${group.items.length})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF14532D),
                      ),
                    ),
                    backgroundColor: const Color(0xFFD1FAE5),
                    side: const BorderSide(color: Color(0xFFA7F3D0)),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ],
    );
  }

  Future<void> _openGroupSheet(
    BuildContext context,
    WidgetRef ref,
    _HiddenAnimalGroup group,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.7,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.s8),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textDisabled,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        group.label,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${group.items.length} animales',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: group.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (ctx, index) {
                    final item = group.items[index];
                    return ListTile(
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('ID #${item.id}'),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                      ),
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        await _openAnimalPreview(context, ref, item.id);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAnimalPreview(
    BuildContext context,
    WidgetRef ref,
    int? id,
  ) async {
    if (id == null) return;
    final repo = ref.read(ganadoRepositoryProvider);
    final animal = await repo.getGanadoById(id).first;
    if (context.mounted && animal != null) {
      showDialog(
        context: context,
        builder: (_) => AnimalPreviewModal(animal: animal),
      );
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Este animal ya no existe en la base de datos.'),
        ),
      );
    }
  }

  _ParsedBitacoraContent _extractHiddenGroups(String raw) {
    final groups = <_HiddenAnimalGroup>[];
    final clean = raw.replaceAllMapped(_hiddenGroupRegex, (match) {
      final key = match.group(1) ?? '';
      final payload = match.group(2) ?? '';
      final items = payload
          .split(';')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .map(_parseAnimalTag)
          .whereType<_HiddenAnimalTag>()
          .toList(growable: false);
      if (items.isNotEmpty) {
        groups.add(_HiddenAnimalGroup(label: _groupLabel(key), items: items));
      }
      return '';
    });
    return _ParsedBitacoraContent(
      visibleContent: clean.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim(),
      hiddenGroups: groups,
    );
  }

  String _groupLabel(String key) {
    return switch (key) {
      'ANIMALES_LOTE' => 'Ver todos los aplicados',
      'ANIMALES_AGREGADOS' => 'Ver todos los agregados',
      'ANIMALES_PENDIENTES' => 'Ver todos los pendientes',
      _ => 'Ver detalle',
    };
  }

  _HiddenAnimalTag? _parseAnimalTag(String raw) {
    final match = _tagRegex.firstMatch(raw);
    if (match == null) return null;
    final id = int.tryParse(match.group(1) ?? '');
    final name = (match.group(2) ?? '').trim();
    if (id == null || name.isEmpty) return null;
    return _HiddenAnimalTag(id: id, name: name);
  }
}

class _ParsedBitacoraContent {
  final String visibleContent;
  final List<_HiddenAnimalGroup> hiddenGroups;
  const _ParsedBitacoraContent({
    required this.visibleContent,
    required this.hiddenGroups,
  });
}

class _HiddenAnimalGroup {
  final String label;
  final List<_HiddenAnimalTag> items;
  const _HiddenAnimalGroup({required this.label, required this.items});
}

class _HiddenAnimalTag {
  final int id;
  final String name;
  const _HiddenAnimalTag({required this.id, required this.name});
}
