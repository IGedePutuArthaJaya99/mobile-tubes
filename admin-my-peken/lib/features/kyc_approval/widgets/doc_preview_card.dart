import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class DocPreviewCard extends StatelessWidget {
  const DocPreviewCard({
    super.key,
    required this.label,
    required this.bytes,
    required this.icon,
  });

  final String label;
  final Uint8List? bytes;
  final IconData icon;



//foto ketika di klik
  void _openZoom(BuildContext context) {
    if (bytes == null) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const SizedBox(width: 14),
                Expanded(

      //  Teks "Logo Toko"
                  child: Text(
                    label,
                    style: const TextStyle(color: AppColors.pureWhite, fontWeight: FontWeight.w700),
                  ),
                ),

      
      // Tombol silang
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.pureWhite),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),

    
    //  Gambar Foto dan setting ukurannya
            Flexible(
              child: InteractiveViewer(
                child: Image.memory(
                  bytes!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Icon(Icons.broken_image_outlined, size: 48, color: AppColors.pureWhite),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


//foto sebelum di klik
  @override
  Widget build(BuildContext context) => InkWell(

//Klik kartu untuk buka detailnya 
    onTap: bytes != null ? () => _openZoom(context) : null,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.lightGray),
      ),
      child: Column(
        children: [

  // Kotak Preview foto kecil
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: bytes != null
                ? Image.memory(
                    bytes!,
                    height: 78,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 78,
                      width: double.infinity,
                      color: AppColors.lightGray.withValues(alpha: 0.35),
                      child: const Icon(Icons.broken_image_outlined, size: 28, color: AppColors.gray),
                    ),
                  )
                : Container(
                    height: 78,
                    width: double.infinity,
                    color: AppColors.lightGray.withValues(alpha: 0.35),
                    child: Icon(icon, size: 28, color: AppColors.gray),
                  ),
          ),

          

    // teks judul di bawah foto ("Logo Toko", "Foto KTP", "Selfie KTP")
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}
