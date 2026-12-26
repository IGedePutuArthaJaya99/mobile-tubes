import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/image_picker_helper.dart';

class SimpleCameraScreen extends StatefulWidget {
  const SimpleCameraScreen({
    super.key,
    this.title = 'Ambil Foto',
    this.preferFrontCamera = false,
    this.showKtpFrame = false,
  });

  final String title;
  final bool preferFrontCamera;
  final bool showKtpFrame;

  @override
  State<SimpleCameraScreen> createState() => _SimpleCameraScreenState();
}

class _SimpleCameraScreenState extends State<SimpleCameraScreen> {
  List<CameraDescription> _cameras = const [];
  CameraController? _controller;
  int _cameraIndex = 0;
  bool _initializing = false;
  bool _capturing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initCameras();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initCameras() async {
    try {
      final list = await availableCameras();
      if (!mounted) return;
      if (list.isEmpty) {
        setState(() => _error = 'Kamera tidak ditemukan pada perangkat ini.');
        return;
      }
      final preferred = widget.preferFrontCamera
          ? CameraLensDirection.front
          : CameraLensDirection.back;
      final idx = list.indexWhere((c) => c.lensDirection == preferred);
      _cameras = list;
      await _startCamera(idx >= 0 ? idx : 0);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Gagal mengakses kamera. Pastikan izin kamera aktif.');
      }
    }
  }

  Future<void> _startCamera(int index) async {
    if (_initializing) return;
    _initializing = true;
    final old = _controller;
    if (mounted) setState(() { _controller = null; _error = null; });
    await old?.dispose();

    final ctrl = CameraController(
      _cameras[index],
      kIsWeb ? ResolutionPreset.low : ResolutionPreset.medium,
      enableAudio: false,
    );
    try {
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() { _controller = ctrl; _cameraIndex = index; });
    } catch (_) {
      await ctrl.dispose();
      if (mounted) setState(() => _error = 'Kamera gagal dibuka. Periksa izin kamera.');
    } finally {
      _initializing = false;
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras.length <= 1 || _capturing || _initializing) return;
    await _startCamera((_cameraIndex + 1) % _cameras.length);
  }

  Future<void> _capture() async {
    final ctrl = _controller;
    if (_capturing || ctrl == null || !ctrl.value.isInitialized) return;
    setState(() => _capturing = true);

    try {
      final file = await ctrl.takePicture();
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > kMaxImageBytes) {
        _showError('Ukuran foto melebihi batas maksimum 10MB.');
        setState(() => _capturing = false);
        return;
      }
      final name = file.name.isNotEmpty
          ? file.name
          : 'camera_${DateTime.now().millisecondsSinceEpoch}.jpg';
      Navigator.pop(context, PickedImageData(bytes: bytes, fileName: name));
    } catch (_) {
      if (!mounted) return;
      setState(() => _capturing = false);
      _showError('Gagal mengambil foto. Silakan coba lagi.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.highlight),
    );
  }

  Widget _buildKtpFrame() => IgnorePointer(
    child: Center(
      child: Container(
        width: 300,
        height: 190,
        alignment: Alignment.bottomCenter,
        padding: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.pureWhite, width: 2),
        ),
        child: const ColoredBox(
          color: Colors.black54,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              'Posisikan KTP di dalam bingkai',
              style: TextStyle(color: AppColors.pureWhite, fontSize: 11),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    final ready = ctrl != null && ctrl.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: AppColors.pureWhite,
        title: Text(widget.title),
        actions: [
          if (_cameras.length > 1)
            IconButton(icon: const Icon(Icons.cameraswitch_outlined), onPressed: _switchCamera),
        ],
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.videocam_off_outlined, size: 48, color: Colors.white70),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.pureWhite)),
                    const SizedBox(height: 14),
                    ElevatedButton(onPressed: _initCameras, child: const Text('Coba Lagi')),
                  ],
                ),
              ),
            )
          : !ready
              ? const Center(child: CircularProgressIndicator(color: AppColors.pureWhite))
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(child: CameraPreview(ctrl)),
                    if (widget.showKtpFrame) _buildKtpFrame(),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 28,
                      child: Center(
                        child: FloatingActionButton.large(
                          backgroundColor: AppColors.pureWhite,
                          foregroundColor: AppColors.brand,
                          onPressed: _capturing ? null : _capture,
                          child: _capturing
                              ? const CircularProgressIndicator(strokeWidth: 2.5)
                              : const Icon(Icons.camera_alt, size: 32),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
