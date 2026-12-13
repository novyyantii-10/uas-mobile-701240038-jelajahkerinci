import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/destinasi_model.dart';
import '../providers/trip_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatter.dart';
import '../utils/rute_helper.dart';
import '../widgets/gambar_destinasi.dart';
import '../widgets/state_view.dart';
import 'detail_destinasi_screen.dart';

/// HALAMAN 3 – Wisata Terdekat dari Saya (fitur pengayaan: lokasi/GPS).
/// Jarak dihitung otomatis dari posisi GPS pengguna ke setiap destinasi,
/// lalu diurutkan dari yang paling dekat.
class TerdekatScreen extends StatelessWidget {
  const TerdekatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wisata terdekat', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (provider.posisiSaya != null)
            IconButton(
              tooltip: 'Perbarui lokasi',
              onPressed: provider.isLoadingLokasi ? null : provider.ambilLokasiSaya,
              icon: const Icon(Icons.my_location_rounded),
            ),
        ],
      ),
      body: _bangunIsi(context, provider),
    );
  }

  Widget _bangunIsi(BuildContext context, TripProvider provider) {
    if (provider.isLoadingLokasi) {
      return const LoadingView(pesan: 'Mencari posisi GPS Anda...');
    }
    if (provider.errorLokasi != null) {
      return StateView(
        isError: true,
        ikon: Icons.location_off_rounded,
        judul: 'Lokasi belum bisa dibaca',
        pesan: provider.errorLokasi!,
        labelAksi: 'Coba lagi',
        onAksi: provider.ambilLokasiSaya,
      );
    }
    if (provider.posisiSaya == null) {
      return StateView(
        ikon: Icons.near_me_rounded,
        judul: 'Temukan wisata terdekat',
        pesan: 'Izinkan akses lokasi agar jarak dari posisi Anda ke setiap destinasi '
            'dihitung otomatis.',
        labelAksi: 'Gunakan lokasi saya',
        onAksi: provider.ambilLokasiSaya,
      );
    }

    final daftar = provider.destinasiTerdekat;
    if (daftar.isEmpty) {
      return const StateView(
        ikon: Icons.landscape_outlined,
        judul: 'Belum ada data destinasi',
        pesan: 'Data destinasi belum tersedia. Tarik layar Beranda untuk memuat ulang.',
      );
    }

    final posisi = provider.posisiSaya!;
    return RefreshIndicator(
      onRefresh: provider.ambilLokasiSaya,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: daftar.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Posisi Anda: ${posisi.latitude.toStringAsFixed(4)}, '
                '${posisi.longitude.toStringAsFixed(4)}',
                style: const TextStyle(color: Colors.black54),
              ),
            );
          }
          final d = daftar[i - 1];
          return _TileTerdekat(
            destinasi: d,
            jarak: provider.jarakKe(d)!,
            palingDekat: i == 1,
          );
        },
      ),
    );
  }
}

class _TileTerdekat extends StatelessWidget {
  const _TileTerdekat({
    required this.destinasi,
    required this.jarak,
    required this.palingDekat,
  });

  final DestinasiModel destinasi;
  final double jarak;
  final bool palingDekat;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: palingDekat
            ? const BorderSide(color: AppTheme.biruDanau, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailDestinasiScreen(destinasi: destinasi)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: GambarDestinasi(
                  destinasi: destinasi,
                  tinggi: 84,
                  radius: BorderRadius.circular(14),
                  ukuranIkon: 34,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (palingDekat)
                      Text('Paling dekat',
                          style: teks.labelMedium?.copyWith(
                              color: AppTheme.biruDanau, fontWeight: FontWeight.w700)),
                    Text(destinasi.nama,
                        style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    Text('${destinasi.kategori}, Kec. ${destinasi.kecamatan}',
                        style: teks.bodySmall?.copyWith(color: Colors.black54)),
                    const SizedBox(height: 6),
                    Text(
                      formatJarak(jarak),
                      style: teks.titleMedium?.copyWith(
                        color: AppTheme.hijauTeh,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol Direct Route -> langsung membuka Google Maps
              IconButton.filled(
                tooltip: 'Buka rute di Google Maps',
                onPressed: () => bukaRuteGoogleMaps(context, destinasi),
                icon: const Icon(Icons.directions_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
