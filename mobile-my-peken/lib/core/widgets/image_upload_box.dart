import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/image_picker_helper.dart';

class ImageUploadBox extends StatelessWidget {
  const ImageUploadBox({
    super.key,
    required this.label,
    required this.hint,
    required this.image,
    required this.onPicked,
    required this.onRemoved,
    this.errorText,
    this.height = 128,
    this.preferFrontCamera = false,
    this.showKtpFrame = false,
  });

  final String label, hint;
  final PickedImageData? image;
  final ValueChanged<PickedImageData> onPicked;
  final VoidCallback onRemoved;
  final String? errorText;
  final double height;
  final bool preferFrontCamera;
  final bool showKtpFrame;

  Future<void> _selectImage(BuildContext context) async {
    final picked = await pickImageWithSheet(
      context,
      cameraTitle: label.replaceAll('*', '').trim(),
      preferFrontCamera: preferFrontCamera,
      showKtpFrame: showKtpFrame,
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        if (image != null)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.brand),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    image!.bytes,
                    height: height,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: height,
                      color: AppColors.lightGray.withValues(alpha: 0.4),
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        image!.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: AppColors.gray),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _selectImage(context),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Ganti', style: TextStyle(fontSize: 12)),
                    ),
                    TextButton(
                      onPressed: onRemoved,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        foregroundColor: AppColors.highlight,
                      ),
                      child: const Text('Hapus', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          InkWell(
            onTap: () => _selectImage(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              height: height,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.offWhite,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: hasError ? AppColors.highlight : AppColors.lightGray,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined, size: 28, color: AppColors.brand),
                  const SizedBox(height: 6),
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const Text(
                    'JPG / PNG · Maks. 10MB',
                    style: TextStyle(fontSize: 10, color: AppColors.gray),
                  ),
                ],
              ),
            ),
          ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(errorText!, style: const TextStyle(fontSize: 11, color: AppColors.highlight)),
        ],
      ],
    );
  }
}
