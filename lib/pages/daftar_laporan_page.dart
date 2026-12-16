import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/laporan_provider.dart';

/// Menampilkan riwayat laporan: thumbnail, catatan, alamat, dan koordinat.
class DaftarLaporanPage extends StatelessWidget {
  const DaftarLaporanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final daftar = context.watch<LaporanProvider>().laporan;

    return Scaffold(
      appBar: AppBar(title: Text('Daftar Laporan (${daftar.length})')),
      body: daftar.isEmpty
          ? const Center(child: Text('Belum ada laporan'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: daftar.length,
                  itemBuilder: (context, index) {
                    final item = daftar[index];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.memory(item.foto,
                              height: 180, fit: BoxFit.cover, cacheWidth: 900),
                          ListTile(
                            title: Text(item.catatan,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text('${item.alamat}\n'
                                '${item.koordinat}\n${item.waktuFormat}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Hapus',
                              onPressed: () => context
                                  .read<LaporanProvider>()
                                  .hapus(index),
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
}
