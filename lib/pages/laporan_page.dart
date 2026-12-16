import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/laporan.dart';
import '../providers/laporan_provider.dart';
import '../services/lokasi_service.dart';
import 'daftar_laporan_page.dart';
import 'kamera_page.dart';

/// Halaman utama: ambil foto, ambil lokasi, isi catatan, lalu simpan.
class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  final ImagePicker _picker = ImagePicker();
  final _catatanController = TextEditingController();

  Uint8List? _foto;
  Position? _posisi;
  String _alamat = 'Belum ada lokasi';
  bool _loadingLokasi = false;

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- Foto

  /// Kamera: di Chrome memakai kamera langsung, di HP memakai kamera bawaan.
  Future<void> _ambilDariKamera() async {
    if (!kIsWeb) {
      await _pilihFoto(ImageSource.camera);
      return;
    }
    try {
      final foto = await Navigator.push<XFile>(
        context,
        MaterialPageRoute(builder: (_) => const KameraPage()),
      );
      if (foto != null) await _simpanFoto(foto);
    } catch (e) {
      _tampilPesan('Gagal mengambil foto: $e');
    }
  }

  Future<void> _pilihFoto(ImageSource source) async {
    try {
      final foto = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1080,
      );
      if (foto != null) await _simpanFoto(foto);
    } catch (e) {
      _tampilPesan('Gagal mengambil foto: $e');
    }
  }

  Future<void> _simpanFoto(XFile file) async {
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() => _foto = bytes);
  }

  // -------------------------------------------------------------- Lokasi

  Future<void> _ambilLokasi() async {
    debugPrint('=== Debug: ambil lokasi ===');
    setState(() => _loadingLokasi = true);
    try {
      final posisi = await LokasiService.ambilPosisi();
      if (!mounted) return;
      setState(() {
        _posisi = posisi;
        _alamat = 'Mengambil alamat...';
      });

      final alamat = await LokasiService.ambilAlamat(
        posisi.latitude,
        posisi.longitude,
      );
      if (!mounted) return;
      setState(() => _alamat = alamat);
    } on LokasiException catch (e) {
      _tampilPesan(e.pesan);
    } catch (e) {
      _tampilPesan('Gagal mengambil lokasi: $e');
    } finally {
      if (mounted) setState(() => _loadingLokasi = false);
    }
  }

  // -------------------------------------------------------------- Simpan

  void _simpanLaporan() {
    if (_foto == null) {
      _tampilPesan('Foto belum diambil');
      return;
    }
    if (_posisi == null) {
      _tampilPesan('Lokasi belum diambil');
      return;
    }
    if (_catatanController.text.trim().isEmpty) {
      _tampilPesan('Catatan belum diisi');
      return;
    }

    context.read<LaporanProvider>().tambah(
      Laporan(
        foto: _foto!,
        latitude: _posisi!.latitude,
        longitude: _posisi!.longitude,
        alamat: _alamat,
        catatan: _catatanController.text.trim(),
        waktu: DateTime.now(),
      ),
    );

    // Kosongkan form supaya siap membuat laporan berikutnya.
    setState(() {
      _foto = null;
      _posisi = null;
      _alamat = 'Belum ada lokasi';
      _catatanController.clear();
    });
    _tampilPesan('Laporan tersimpan!');
  }

  void _bukaDaftar() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DaftarLaporanPage()),
    );
  }

  void _tampilPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    final jumlah = context.watch<LaporanProvider>().laporan.length;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E1B4B), Color(0xFF6D28D9)],
            ),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Laporan Media',
                style: TextStyle(fontWeight: FontWeight.w800)),
            Text('Foto dan lokasi kejadian',
                style: TextStyle(fontSize: 13)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Daftar Laporan',
            onPressed: _bukaDaftar,
            icon: Badge(
              isLabelVisible: jumlah > 0,
              label: Text('$jumlah'),
              child: const Icon(Icons.history),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPreviewFoto(),
                const SizedBox(height: 12),
                _buildTombolFoto(),
                const SizedBox(height: 16),
                _buildKartuLokasi(),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _loadingLokasi ? null : _ambilLokasi,
                  icon: const Icon(Icons.my_location),
                  label: const Text('Ambil Lokasi'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _catatanController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Laporan',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _simpanLaporan,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Simpan Laporan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewFoto() {
    if (_foto != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.memory(_foto!, height: 220, fit: BoxFit.cover),
      );
    }
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE0E7FF), Color(0xFFFFE4E0)],
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_rounded, size: 56, color: Color(0xFF4338CA)),
          SizedBox(height: 8),
          Text('Belum ada foto'),
        ],
      ),
    );
  }

  Widget _buildTombolFoto() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _ambilDariKamera,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Kamera'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pilihFoto(ImageSource.gallery),
            icon: const Icon(Icons.image),
            label: const Text('Gallery'),
          ),
        ),
      ],
    );
  }

  Widget _buildKartuLokasi() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.location_on, color: Colors.red),
        title: Text(
          _posisi == null
              ? 'Lokasi belum diambil'
              : '${_posisi!.latitude.toStringAsFixed(6)}, '
                    '${_posisi!.longitude.toStringAsFixed(6)}',
        ),
        subtitle: Text(_alamat),
        trailing: _loadingLokasi
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _ambilLokasi,
              ),
      ),
    );
  }
}
