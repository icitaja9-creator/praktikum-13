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

// Warna utama halaman (senada dengan AppBar).
const _warnaGelap = Color(0xFF1E1B4B);
const _warnaUngu = Color(0xFF6D28D9);
const _warnaIndigo = Color(0xFF4338CA);
const _warnaGaris = Color(0xFFDDD6FE);
const _warnaLatar = Color(0xFFF5F3FF);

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
      backgroundColor: _warnaLatar,
      appBar: AppBar(
        toolbarHeight: 76,
        foregroundColor: Colors.white,
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [_warnaGelap, _warnaUngu]),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Laporan Media',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            Text('Foto dan lokasi kejadian', style: TextStyle(fontSize: 13)),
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
                _judulBagian(1, 'Foto kejadian'),
                const SizedBox(height: 10),
                _buildPreviewFoto(),
                const SizedBox(height: 12),
                _buildTombolFoto(),
                const SizedBox(height: 22),
                _judulBagian(2, 'Lokasi'),
                const SizedBox(height: 10),
                _buildKartuLokasi(),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _loadingLokasi ? null : _ambilLokasi,
                  style: _gayaUtama(),
                  icon: const Icon(Icons.my_location),
                  label: const Text('Ambil Lokasi'),
                ),
                const SizedBox(height: 22),
                _judulBagian(3, 'Catatan'),
                const SizedBox(height: 10),
                TextField(
                  controller: _catatanController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Catatan Laporan',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: _warnaGaris),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: _warnaGaris),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: _warnaUngu, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _buildTombolSimpan(),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------ Bagian-bagian UI

  /// Judul bagian dengan lingkaran bernomor.
  Widget _judulBagian(int nomor, String teks) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [_warnaGelap, _warnaUngu]),
          ),
          child: Text(
            '$nomor',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          teks,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _warnaGelap,
          ),
        ),
      ],
    );
  }

  ButtonStyle _gayaUtama() {
    return ElevatedButton.styleFrom(
      backgroundColor: _warnaUngu,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
        border: Border.all(color: _warnaGaris),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE0E7FF), Color(0xFFFFE4E0)],
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_rounded, size: 56, color: _warnaIndigo),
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
            style: _gayaUtama(),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Kamera'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pilihFoto(ImageSource.gallery),
            style: OutlinedButton.styleFrom(
              foregroundColor: _warnaIndigo,
              backgroundColor: Colors.white,
              side: const BorderSide(color: _warnaGaris, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.image),
            label: const Text('Gallery'),
          ),
        ),
      ],
    );
  }

  Widget _buildKartuLokasi() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _warnaGaris),
      ),
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFFFE4E0),
          ),
          child: const Icon(Icons.location_on, color: Colors.red),
        ),
        title: Text(
          _posisi == null
              ? 'Lokasi belum diambil'
              : '${_posisi!.latitude.toStringAsFixed(6)}, '
                    '${_posisi!.longitude.toStringAsFixed(6)}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(_alamat),
        trailing: _loadingLokasi
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                icon: const Icon(Icons.refresh, color: _warnaIndigo),
                onPressed: _ambilLokasi,
              ),
      ),
    );
  }

  Widget _buildTombolSimpan() {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [_warnaGelap, _warnaUngu]),
      ),
      child: ElevatedButton.icon(
        onPressed: _simpanLaporan,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: const Icon(Icons.save_rounded),
        label: const Text(
          'Simpan Laporan',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
    );
  }
}
