import 'package:flutter/material.dart';

import '../models/destinasi_model.dart';
import '../utils/kategori_util.dart';

/// Menampilkan foto destinasi dari assets.
/// Jika file gambar belum ada / gagal dibaca, `errorBuilder` menampilkan
/// pengganti (warna kategori + ikon) sehingga aplikasi TIDAK crash.
class GambarDestinasi extends StatelessWidget {
  const GambarDestinasi({
    super.key,
    required this.destinasi,
    this.tinggi,
    this.radius = BorderRadius.zero,
    this.ukuranIkon = 56,
  });

  final DestinasiModel destinasi;
  final double? tinggi;
  final BorderRadius radius;
  final double ukuranIkon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        height: tinggi,
        width: double.infinity,
        child: Image.asset(
          destinasi.imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: KategoriUtil.warna(destinasi.kategori),
            child: Center(
              child: Icon(
                KategoriUtil.ikon(destinasi.kategori),
                size: ukuranIkon,
                color: Colors.white70,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
