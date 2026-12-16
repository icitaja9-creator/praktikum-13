import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_12_media/models/laporan.dart';
import 'package:praktikum_12_media/providers/laporan_provider.dart';
import 'package:praktikum_12_media/utils/validator.dart';

Laporan contoh(String catatan) => Laporan(
      foto: Uint8List(0),
      latitude: -0.9,
      longitude: 100.35,
      alamat: 'Padang',
      catatan: catatan,
      waktu: DateTime(2026, 1, 5, 8, 7),
    );

void main() {
  test('koordinat memakai 6 desimal', () {
    expect(contoh('a').koordinat, '-0.900000, 100.350000');
  });
  test('waktu diformat dua digit', () {
    expect(contoh('a').waktuFormat, '05/01/2026 08:07');
  });
  test('laporan terbaru di urutan atas, lalu bisa dihapus', () {
    final p = LaporanProvider()
      ..tambah(contoh('lama'))
      ..tambah(contoh('baru'));
    expect(p.laporan.first.catatan, 'baru');
    p.hapus(0);
    expect(p.laporan.single.catatan, 'lama');
  });
  test('bagi dengan nol memicu assert', () {
    expect(() => bagi(10, 0), throwsA(isA<AssertionError>()));
  });
}
