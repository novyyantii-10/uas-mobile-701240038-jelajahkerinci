import 'package:flutter/material.dart';

import '../models/destinasi_model.dart';
import '../services/maps_service.dart';

/// Membuka rute Google Maps dan menampilkan pesan jika gagal.
/// ScaffoldMessenger diambil SEBELUM `await` agar aman dipakai
/// setelah proses async (menghindari warning use_build_context_synchronously).
Future<void> bukaRuteGoogleMaps(BuildContext context, DestinasiModel destinasi) async {
  final messenger = ScaffoldMessenger.of(context);
  final berhasil = await MapsService.bukaRute(
    latitude: destinasi.latitude,
    longitude: destinasi.longitude,
  );
  if (!berhasil) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Tidak dapat membuka Google Maps di perangkat ini.')),
    );
  }
}
