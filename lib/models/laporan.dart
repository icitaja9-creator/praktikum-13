import 'dart:typed_data';

/// Data satu laporan: foto, lokasi, catatan, dan waktu dibuat.
class Laporan {
  final Uint8List foto;
  final double latitude;
  final double longitude;
  final String alamat;
  final String catatan;
  final DateTime waktu;

  const Laporan({
    required this.foto,
    required this.latitude,
    required this.longitude,
    required this.alamat,
    required this.catatan,
    required this.waktu,
  });

  String get koordinat =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  String get waktuFormat {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(waktu.day)}/${dua(waktu.month)}/${waktu.year} '
        '${dua(waktu.hour)}:${dua(waktu.minute)}';
  }
}
