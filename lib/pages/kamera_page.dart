import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Halaman kamera langsung (dipakai di Chrome).
/// Mengembalikan [XFile] lewat Navigator.pop saat foto diambil.
class KameraPage extends StatefulWidget {
  const KameraPage({super.key});

  @override
  State<KameraPage> createState() => _KameraPageState();
}

class _KameraPageState extends State<KameraPage> {
  CameraController? _controller;
  String? _error;
  bool _mengambil = false;

  @override
  void initState() {
    super.initState();
    _nyalakanKamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _nyalakanKamera() async {
    try {
      final daftar = await availableCameras();
      if (daftar.isEmpty) {
        if (!mounted) return;
        setState(() => _error = 'Kamera tidak ditemukan');
        return;
      }
      final controller = CameraController(
        daftar.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(
        () => _error =
            'Kamera gagal (${e.code}). Izinkan akses kamera di browser.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Kamera gagal: $e');
    }
  }

  Future<void> _ambilFoto() async {
    final controller = _controller;
    if (controller == null || _mengambil) return;
    setState(() => _mengambil = true);
    try {
      final foto = await controller.takePicture();
      if (!mounted) return;
      Navigator.pop(context, foto);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal mengambil foto: $e';
        _mengambil = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    Widget isi;
    if (_error != null) {
      isi = Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _error!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      );
    } else if (controller == null) {
      isi = const CircularProgressIndicator();
    } else {
      isi = Column(
        children: [
          Expanded(child: Center(child: CameraPreview(controller))),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _mengambil ? null : _ambilFoto,
              icon: const Icon(Icons.camera_alt),
              label: Text(_mengambil ? 'Memproses...' : 'Ambil Foto'),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kamera')),
      body: Center(child: isi),
    );
  }
}
