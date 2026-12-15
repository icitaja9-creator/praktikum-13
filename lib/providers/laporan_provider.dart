import 'package:flutter/foundation.dart';

import '../models/laporan.dart';

/// Menyimpan daftar laporan di memori dan memberi tahu UI saat berubah.
class LaporanProvider extends ChangeNotifier {
  final List<Laporan> _laporan = [];

  List<Laporan> get laporan => List.unmodifiable(_laporan);

  void tambah(Laporan laporan) {
    // Laporan terbaru ditaruh paling atas.
    _laporan.insert(0, laporan);
    notifyListeners();
  }

  void hapus(int index) {
    _laporan.removeAt(index);
    notifyListeners();
  }
}
