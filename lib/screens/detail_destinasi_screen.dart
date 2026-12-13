import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/destinasi_model.dart';
import '../providers/trip_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatter.dart';
import '../utils/kategori_util.dart';
import '../utils/rute_helper.dart';
import '../widgets/gambar_destinasi.dart';
import 'form_rencana_screen.dart';

/// HALAMAN 2 – Detail Destinasi.
/// Menerima objek DestinasiModel dari halaman sebelumnya lewat constructor.
class DetailDestinasiScreen extends StatelessWidget {
  const DetailDestinasiScreen({super.key, required this.destinasi});

  final DestinasiModel destinasi;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    // Ambil versi terbaru dari provider (mis. status favorit baru diubah),
    // jika tidak ketemu pakai data yang dikirim.
    final d = provider.cariDestinasiById(destinasi.id) ?? destinasi;
    final jarak = provider.jarakKe(d);
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppTheme.hijauTeh,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: d.isFavorit ? 'Hapus dari favorit' : 'Simpan ke favorit',
                onPressed: () => provider.toggleFavorit(d),
                icon: Icon(d.isFavorit ? Icons.favorite_rounded : Icons.favorite_border_rounded),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'gambar-${d.id}',
                    child: GambarDestinasi(destinasi: d, ukuranIkon: 96),
                  ),
                  // Lapisan gelap agar teks putih terbaca di atas foto
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x66000000), Color(0x00000000), Color(0xB3000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          d.nama,
                          style: teks.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kec. ${d.kecamatan}, Kabupaten Kerinci',
                          style: teks.bodyMedium?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: Icon(KategoriUtil.ikon(d.kategori), size: 18),
                        label: Text(d.kategori),
                      ),
                      Chip(
                        avatar: const Icon(Icons.star_rounded, size: 18, color: AppTheme.mentari),
                        label: Text('${d.rating.toStringAsFixed(1)} / 5'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: Column(
                      children: [
                        _BarisInfo(
                          ikon: Icons.confirmation_number_outlined,
                          label: 'Estimasi tiket',
                          nilai: d.estimasiBiaya == 0
                              ? 'Gratis'
                              : '${formatRupiah(d.estimasiBiaya)} / orang',
                        ),
                        const Divider(height: 1, indent: 56),
                        _BarisInfo(
                          ikon: Icons.schedule_rounded,
                          label: 'Jam buka',
                          nilai: d.jamBuka,
                        ),
                        const Divider(height: 1, indent: 56),
                        _BarisInfo(
                          ikon: Icons.near_me_outlined,
                          label: 'Jarak dari Anda',
                          nilai: provider.isLoadingLokasi
                              ? 'Mencari lokasi...'
                              : jarak != null
                                  ? formatJarak(jarak)
                                  : 'Ketuk untuk menghitung',
                          onTap: provider.isLoadingLokasi ? null : provider.ambilLokasiSaya,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Tentang destinasi',
                      style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(d.deskripsi, style: teks.bodyLarge?.copyWith(height: 1.55)),
                  const SizedBox(height: 24),
                  Text('Fasilitas',
                      style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: d.fasilitas
                        .map((f) => Chip(
                              avatar: const Icon(Icons.check_circle_outline, size: 18),
                              label: Text(f),
                            ))
                        .toList(),
                  ),
                  if (provider.errorLokasi != null) ...[
                    const SizedBox(height: 16),
                    Text(provider.errorLokasi!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, -4))],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => bukaRuteGoogleMaps(context, d),
                icon: const Icon(Icons.directions_rounded),
                label: const Text('Rute'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                // Kirim data destinasi ke Form agar nama destinasi terisi otomatis
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FormRencanaScreen(destinasi: d)),
                ),
                icon: const Icon(Icons.edit_calendar_rounded),
                label: const Text('Rencanakan kunjungan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisInfo extends StatelessWidget {
  const _BarisInfo({required this.ikon, required this.label, required this.nilai, this.onTap});

  final IconData ikon;
  final String label;
  final String nilai;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(ikon, color: AppTheme.hijauTeh),
      title: Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
      subtitle: Text(
        nilai,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.batu),
      ),
      trailing: onTap == null ? null : const Icon(Icons.refresh_rounded),
    );
  }
}
