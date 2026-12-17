import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/laporan_provider.dart';

// Warna senada dengan halaman utama.
const _warnaGelap = Color(0xFF1E1B4B);
const _warnaUngu = Color(0xFF6D28D9);
const _warnaIndigo = Color(0xFF4338CA);
const _warnaGaris = Color(0xFFDDD6FE);
const _warnaLatar = Color(0xFFF5F3FF);

/// Menampilkan riwayat laporan: thumbnail, catatan, alamat, dan koordinat.
class DaftarLaporanPage extends StatelessWidget {
  const DaftarLaporanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final daftar = context.watch<LaporanProvider>().laporan;

    return Scaffold(
      backgroundColor: _warnaLatar,
      appBar: AppBar(
        foregroundColor: Colors.white,
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [_warnaGelap, _warnaUngu]),
          ),
        ),
        title: Text(
          'Daftar Laporan (${daftar.length})',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: daftar.isEmpty
          ? const _TampilanKosong()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daftar.length,
                  itemBuilder: (context, index) {
                    final item = daftar[index];
                    return Container(
                      clipBehavior: Clip.antiAlias,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _warnaGaris),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.memory(
                            item.foto,
                            height: 180,
                            fit: BoxFit.cover,
                            cacheWidth: 900,
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.catatan,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: _warnaGelap,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _baris(Icons.place, item.alamat),
                                      _baris(Icons.my_location, item.koordinat),
                                      _baris(
                                        Icons.access_time,
                                        item.waktuFormat,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  color: Colors.red,
                                  tooltip: 'Hapus',
                                  onPressed: () => context
                                      .read<LaporanProvider>()
                                      .hapus(index),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }

  /// Satu baris keterangan: ikon kecil + teks.
  Widget _baris(IconData ikon, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, size: 16, color: _warnaIndigo),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              teks,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan saat belum ada laporan.
class _TampilanKosong extends StatelessWidget {
  const _TampilanKosong();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_rounded, size: 72, color: _warnaIndigo),
          SizedBox(height: 12),
          Text(
            'Belum ada laporan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _warnaGelap,
            ),
          ),
        ],
      ),
    );
  }
}
