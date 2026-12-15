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
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            item.foto,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          item.catatan,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${item.alamat}\n'
                          '${item.koordinat}\n'
                          '${item.waktuFormat}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Hapus',
                          onPressed: () =>
                              context.read<LaporanProvider>().hapus(index),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
