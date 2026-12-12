import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Full-size, zoomable photo in a dialog.
Future<void> showPhoto(BuildContext context, String path) => showDialog<void>(
  context: context,
  builder: (_) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    clipBehavior: Clip.antiAlias,
    child: InteractiveViewer(child: Image.file(File(path))),
  ),
);

/// Rounded photo thumbnail that opens [showPhoto].
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({super.key, required this.path, this.height = 150, this.label});

  final String path;
  final double height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showPhoto(context, path),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: height,
            width: double.infinity,
            color: AppColors.photoBg,
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, color: AppColors.muted),
            ),
          ),
        ),
      ),
    );
  }
}
