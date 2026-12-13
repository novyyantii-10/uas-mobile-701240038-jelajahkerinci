import 'package:flutter/material.dart';

import '../models/destinasi_model.dart';
import '../utils/app_theme.dart';
import '../utils/formatter.dart';
import '../utils/kategori_util.dart';
import 'gambar_destinasi.dart';

/// Kartu destinasi di halaman Beranda.
/// Widget ini "bodoh" (stateless): hanya menerima data & callback dari luar.
class DestinasiCard extends StatelessWidget {
  const DestinasiCard({
    super.key,
    required this.destinasi,
    required this.onTap,
    required this.onFavorit,
    this.jarakMeter,
  });

  final DestinasiModel destinasi;
  final VoidCallback onTap;
  final VoidCallback onFavorit;
  final double? jarakMeter;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                // Hero = animasi gambar "terbang" ke halaman detail (tag harus sama)
                Hero(
                  tag: 'gambar-${destinasi.id}',
                  child: GambarDestinasi(destinasi: destinasi, tinggi: 190),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: _Lencana(
                    ikon: KategoriUtil.ikon(destinasi.kategori),
                    teks: destinasi.kategori,
                  ),
                ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: IconButton(
                    onPressed: onFavorit,
                    tooltip: destinasi.isFavorit ? 'Hapus dari favorit' : 'Simpan ke favorit',
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                    icon: Icon(
                      destinasi.isFavorit
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: const Color(0xFFD64545),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: _Lencana(
                    ikon: Icons.star_rounded,
                    teks: destinasi.rating.toStringAsFixed(1),
                    warnaIkon: AppTheme.mentari,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destinasi.nama,
                    style: teks.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.batu,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 16, color: Colors.black54),
                      const SizedBox(width: 4),
                      Text('Kec. ${destinasi.kecamatan}',
                          style: teks.bodyMedium?.copyWith(color: Colors.black54)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        destinasi.estimasiBiaya == 0
                            ? 'Gratis'
                            : '${formatRupiah(destinasi.estimasiBiaya)} / orang',
                        style: teks.titleSmall?.copyWith(
                          color: AppTheme.hijauTeh,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (jarakMeter != null) ...[
                        const Icon(Icons.near_me_rounded, size: 16, color: AppTheme.biruDanau),
                        const SizedBox(width: 4),
                        Text(
                          formatJarak(jarakMeter!),
                          style: teks.labelLarge?.copyWith(color: AppTheme.biruDanau),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label kecil semi-transparan di atas foto.
class _Lencana extends StatelessWidget {
  const _Lencana({required this.ikon, required this.teks, this.warnaIkon = Colors.white});

  final IconData ikon;
  final String teks;
  final Color warnaIkon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 15, color: warnaIkon),
          const SizedBox(width: 4),
          Text(teks,
              style: const TextStyle(
                  color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
