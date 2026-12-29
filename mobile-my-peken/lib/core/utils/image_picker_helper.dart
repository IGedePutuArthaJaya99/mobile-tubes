import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../widgets/simple_camera_screen.dart';

const int kMaxImageBytes = 10 * 1024 * 1024;

class PickedImageData {
  const PickedImageData({
    required this.bytes,
    required this.fileName,
  });

  final Uint8List bytes;
  final String fileName;

  String toBase64() => base64Encode(bytes);

  static PickedImageData? fromBase64(String? raw, {String fileName = 'dokumen.jpg'}) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return PickedImageData(bytes: base64Decode(raw), fileName: fileName);
    } catch (_) {
      return null;
    }
  }
}

Future<PickedImageData?> pickImageWithSheet(
  BuildContext context, {
  String cameraTitle = 'Ambil Foto',
  bool preferFrontCamera = false,
  bool showKtpFrame = false,
}) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: AppColors.pureWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              'Pilih Sumber Foto',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined, color: AppColors.brand),
            title: const Text('Ambil dari Kamera'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: AppColors.brand),
            title: const Text('Pilih dari Galeri'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );

  if (source == null || !context.mounted) return null;


//buka kamera
  if (source == ImageSource.camera) {
    return Navigator.push<PickedImageData>(
      context,
      MaterialPageRoute(
        builder: (_) => SimpleCameraScreen(
          title: cameraTitle,
          preferFrontCamera: preferFrontCamera,
          showKtpFrame: showKtpFrame,
        ),
      ),
    );
  }

//buka folder galeri
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 640,
      imageQuality: 45,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > kMaxImageBytes) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ukuran file melebihi batas maksimum 10MB.'),
            backgroundColor: AppColors.highlight,
          ),
        );
      }
      return null;
    }

  //hasil dari ambil dari galeri
    return PickedImageData(bytes: bytes, fileName: file.name);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka galeri. Pastikan izin media aktif.'),
          backgroundColor: AppColors.highlight,
        ),
      );
    }
    return null;
  }
}
