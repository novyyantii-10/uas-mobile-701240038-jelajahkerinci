import 'package:url_launcher/url_launcher.dart';

/// Membuka Google Maps dengan rute dari posisi pengguna ke tujuan.
class MapsService {
  MapsService._();

  static Future<bool> bukaRute({
    required double latitude,
    required double longitude,
  }) async {
    // Format resmi Google Maps URL: jika aplikasi Google Maps terpasang,
    // Android otomatis membukanya; jika tidak, terbuka di browser.
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$latitude,$longitude',
      'travelmode': 'driving',
    });
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
