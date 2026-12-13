import 'package:geolocator/geolocator.dart';

/// Error khusus lokasi agar pesan ke pengguna jelas.
class LokasiException implements Exception {
  const LokasiException(this.pesan);
  final String pesan;

  @override
  String toString() => pesan;
}

/// Service untuk membaca GPS dan menghitung jarak (package geolocator).
class LokasiService {
  /// Alur: cek GPS aktif -> cek/minta izin -> ambil posisi.
  Future<Position> ambilPosisiSaatIni() async {
    final gpsAktif = await Geolocator.isLocationServiceEnabled();
    if (!gpsAktif) {
      throw const LokasiException(
          'Lokasi (GPS) di HP belum aktif. Nyalakan lokasi lalu coba lagi.');
    }

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission(); // muncul pop-up izin
    }
    if (izin == LocationPermission.denied) {
      throw const LokasiException(
          'Izin lokasi ditolak. Izinkan akses lokasi agar jarak bisa dihitung.');
    }
    if (izin == LocationPermission.deniedForever) {
      throw const LokasiException(
          'Izin lokasi diblokir. Buka Pengaturan > Aplikasi > JelajahKerinci > Izin, lalu izinkan Lokasi.');
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      // Jika GPS lambat/timeout, pakai posisi terakhir yang tersimpan di HP.
      final posisiTerakhir = await Geolocator.getLastKnownPosition();
      if (posisiTerakhir != null) {
        return posisiTerakhir;
      }
      throw const LokasiException(
          'Gagal mendapatkan lokasi. Coba lagi di area terbuka.');
    }
  }

  /// Jarak garis lurus (meter) antara dua koordinat (rumus Haversine).
  double hitungJarakMeter({
    required double latAwal,
    required double lngAwal,
    required double latTujuan,
    required double lngTujuan,
  }) {
    return Geolocator.distanceBetween(latAwal, lngAwal, latTujuan, lngTujuan);
  }
}
