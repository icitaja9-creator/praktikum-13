// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// Error lokasi dengan pesan yang siap ditampilkan ke pengguna.
class LokasiException implements Exception {
  final String pesan;
  const LokasiException(this.pesan);

  @override
  String toString() => pesan;
}

/// Semua urusan lokasi: izin, GPS, koordinat, dan alamat.
class LokasiService {
  LokasiService._();

  /// Memastikan GPS aktif dan izin lokasi diberikan.
  static Future<void> _pastikanSiap() async {
    final aktif = await Geolocator.isLocationServiceEnabled();
    if (!aktif) {
      throw const LokasiException('GPS tidak aktif. Aktifkan lokasi.');
    }

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.denied) {
      throw const LokasiException('Permission lokasi ditolak');
    }
    if (izin == LocationPermission.deniedForever) {
      throw const LokasiException(
        'Permission lokasi ditolak permanen. '
        'Izinkan lewat pengaturan situs/aplikasi.',
      );
    }
  }

  /// Mengambil posisi saat ini (latitude, longitude).
  static Future<Position> ambilPosisi() async {
    await _pastikanSiap();
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
    } on TimeoutException {
      throw const LokasiException('Waktu pengambilan lokasi habis. Coba lagi.');
    } catch (_) {
      throw const LokasiException(
        'Lokasi tidak tersedia. Pastikan GPS aktif dan izin lokasi diberikan.',
      );
    }
  }

  /// Mengubah koordinat menjadi alamat. Tidak pernah melempar error:
  /// kalau gagal, mengembalikan teks pengganti.
  static Future<String> ambilAlamat(double lat, double lng) async {
    try {
      final alamat = kIsWeb
          ? await _alamatWeb(lat, lng)
          : await _alamatMobile(lat, lng);
      return alamat ?? 'Alamat tidak ditemukan';
    } catch (_) {
      return 'Alamat gagal dimuat. Cek koneksi internet.';
    }
  }

  // Android/iOS: memakai package geocoding.
  static Future<String?> _alamatMobile(double lat, double lng) async {
    final hasil = await placemarkFromCoordinates(lat, lng);
    if (hasil.isEmpty) return null;
    final p = hasil.first;
    final bagian = [
      p.street,
      p.subLocality,
      p.locality,
      p.administrativeArea,
    ].where((e) => e != null && e.isNotEmpty);
    return bagian.isEmpty ? null : bagian.join(', ');
  }

  // Web: package geocoding tidak mendukung web, jadi memakai layanan
  // reverse geocoding OpenStreetMap (Nominatim).
  static Future<String?> _alamatWeb(double lat, double lng) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': '$lat',
      'lon': '$lng',
      'zoom': '18',
      'addressdetails': '1',
      'accept-language': 'id',
    });
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return null;

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final a = data['address'] as Map<String, dynamic>?;
    if (a != null) {
      final bagian = [
        a['road'],
        a['suburb'] ?? a['village'] ?? a['neighbourhood'],
        a['city'] ?? a['town'] ?? a['county'],
        a['state'],
      ].whereType<String>().where((e) => e.isNotEmpty);
      if (bagian.isNotEmpty) return bagian.join(', ');
    }
    return data['display_name'] as String?;
  }
}
