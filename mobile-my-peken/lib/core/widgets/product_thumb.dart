import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProductThumb extends StatelessWidget {
  const ProductThumb({
    super.key,
    required this.path,
    this.memoryBytes,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.borderRadius = 8,
  });

  final String path;
  final Uint8List? memoryBytes;
  final double? width, height;
  final BoxFit fit;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: AppColors.offWhite,
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, color: AppColors.gray),
    );

    final Widget img;
    if (memoryBytes != null) {
      img = Image.memory(
        memoryBytes!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (path.startsWith('http')) {
      img = Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      img = Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return ClipRRect(borderRadius: BorderRadius.circular(borderRadius), child: img);
  }
}
