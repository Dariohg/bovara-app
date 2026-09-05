import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../../../core/services/app_logger.dart';
import '../../../../core/theme/app_theme.dart';

class GanadoImage extends StatefulWidget {
  final String? imagenUrl;
  final String sexo;
  final double size;
  final bool isCircle;

  const GanadoImage({
    super.key,
    required this.imagenUrl,
    required this.sexo,
    this.size = 50,
    this.isCircle = true,
  });

  @override
  State<GanadoImage> createState() => _GanadoImageState();
}

class _GanadoImageState extends State<GanadoImage> {
  File? _resolvedFile;
  bool _resolved = false;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(GanadoImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagenUrl != widget.imagenUrl) {
      _resolved = false;
      _resolvedFile = null;
      _resolve();
    }
  }

  Future<void> _resolve() async {
    if (widget.imagenUrl == null || widget.imagenUrl!.isEmpty) {
      if (mounted) setState(() => _resolved = true);
      return;
    }
    try {
      final file = File(widget.imagenUrl!);
      if (await file.exists()) {
        if (mounted) setState(() { _resolvedFile = file; _resolved = true; });
        return;
      }
      final appDir = await getApplicationDocumentsDirectory();
      final fixedPath = File('${appDir.path}/${p.basename(widget.imagenUrl!)}');
      if (await fixedPath.exists()) {
        if (mounted) setState(() { _resolvedFile = fixedPath; _resolved = true; });
        return;
      }
      if (mounted) setState(() => _resolved = true);
    } catch (e, st) {
      AppLogger.error(e, st, 'GanadoImage');
      if (mounted) setState(() => _resolved = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imagenUrl == null || widget.imagenUrl!.isEmpty) {
      return _buildPlaceholder();
    }
    if (!_resolved) {
      return _buildContainer(color: AppColors.border);
    }
    if (_resolvedFile != null) {
      return _buildImage(_resolvedFile!);
    }
    return _buildPlaceholder();
  }

  Widget _buildImage(File file) {
    if (widget.isCircle) {
      return ClipOval(
        child: Image.file(
          file,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          cacheWidth: (widget.size * 2).toInt(),
          semanticLabel: 'Foto del animal',
          errorBuilder: (_,__,___) => _buildPlaceholder(),
        ),
      );
    } else {
      return Image.file(
        file,
        fit: BoxFit.cover,
        cacheWidth: 800,
        semanticLabel: 'Foto del animal',
        errorBuilder: (_,__,___) => _buildPlaceholder(),
      );
    }
  }

  Widget _buildPlaceholder() {
    final icon = widget.sexo.toLowerCase().contains('macho') ? Icons.male : Icons.female;
    return _buildContainer(
      color: AppColors.surfaceSub,
      child: Icon(icon, size: widget.size * 0.6, color: AppColors.textMuted),
    );
  }

  Widget _buildContainer({Color? color, Widget? child}) {
    if (widget.isCircle) {
      return Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: child,
      );
    } else {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: color,
        alignment: Alignment.center,
        child: child,
      );
    }
  }
}
