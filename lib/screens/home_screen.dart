import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/destinasi_model.dart';
import '../providers/trip_provider.dart';
import '../utils/app_theme.dart';
import '../utils/kategori_util.dart';
import '../widgets/destinasi_card.dart';
import '../widgets/state_view.dart';
import 'detail_destinasi_screen.dart';
import 'rencana_trip_screen.dart';

/// HALAMAN 1 – Beranda / Katalog Wisata.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _cariController = TextEditingController();

  @override
  void dispose() {
    _cariController.dispose(); // controller wajib di-dispose agar tidak bocor memori
    super.dispose();
  }

  /// NAVIGASI + KIRIM DATA: objek destinasi dikirim lewat constructor.
  void _bukaDetail(DestinasiModel destinasi) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailDestinasiScreen(destinasi: destinasi)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch = halaman ini akan build ulang setiap provider memanggil notifyListeners()
    final provider = context.watch<TripProvider>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // ikon status bar putih di atas header hijau
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: provider.muatDestinasi,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _bangunHeader(context, provider)),
              SliverToBoxAdapter(child: _bangunChipKategori(provider)),
              ..._bangunDaftar(provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bangunHeader(BuildContext context, TripProvider provider) {
    final teks = Theme.of(context).textTheme;
    final jumlahRencana = provider.daftarRencana.length;
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppTheme.hijauTeh,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('JelajahKerinci',
                        style: teks.labelLarge?.copyWith(color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(
                      'Mau ke mana hari ini?',
                      style: teks.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol ke halaman Rencana Trip Saya (+ badge jumlah rencana)
              IconButton(
                tooltip: 'Rencana Trip Saya',
                style: IconButton.styleFrom(backgroundColor: Colors.white),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RencanaTripScreen()),
                ),
                icon: Badge(
                  isLabelVisible: jumlahRencana > 0,
                  label: Text('$jumlahRencana'),
                  child: const Icon(Icons.event_note_rounded, color: AppTheme.hijauTeh),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // ValueListenableBuilder agar tombol X muncul hanya saat ada teks
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _cariController,
            builder: (context, nilai, _) => TextField(
              controller: _cariController,
              onChanged: provider.cari,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari gunung, danau, kecamatan...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: nilai.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _cariController.clear();
                          provider.cari('');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bangunChipKategori(TripProvider provider) {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        itemCount: TripProvider.daftarKategori.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final kategori = TripProvider.daftarKategori[i];
          return ChoiceChip(
            avatar: Icon(KategoriUtil.ikon(kategori), size: 18),
            label: Text(kategori),
            selected: provider.kategoriTerpilih == kategori,
            showCheckmark: false,
            onSelected: (_) => provider.pilihKategori(kategori),
          );
        },
      ),
    );
  }

  /// Memilih tampilan sesuai STATE: loading / error / empty / data.
  List<Widget> _bangunDaftar(TripProvider provider) {
    if (provider.isLoadingDestinasi) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingView(pesan: 'Memuat destinasi wisata...'),
        ),
      ];
    }

    if (provider.errorDestinasi != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateView(
            isError: true,
            ikon: Icons.cloud_off_rounded,
            judul: 'Data destinasi gagal dimuat',
            pesan: provider.errorDestinasi!,
            labelAksi: 'Coba lagi',
            onAksi: provider.muatDestinasi,
          ),
        ),
      ];
    }

    if (provider.isDestinasiEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateView(
            ikon: Icons.search_off_rounded,
            judul: 'Destinasi tidak ditemukan',
            pesan: provider.kategoriTerpilih == 'Favorit'
                ? 'Belum ada favorit. Ketuk ikon hati pada destinasi untuk menyimpannya.'
                : 'Coba kata kunci lain atau tampilkan semua kategori.',
            labelAksi: 'Tampilkan semua',
            onAksi: () {
              _cariController.clear();
              provider.resetFilter();
            },
          ),
        ),
      ];
    }

    final daftar = provider.destinasiTampil;
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        sliver: SliverToBoxAdapter(
          child: Text(
            '${daftar.length} destinasi di Kabupaten Kerinci',
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.batu),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        sliver: SliverList.builder(
          itemCount: daftar.length,
          itemBuilder: (context, i) {
            final d = daftar[i];
            return DestinasiCard(
              destinasi: d,
              jarakMeter: provider.jarakKe(d),
              onTap: () => _bukaDetail(d),
              onFavorit: () => provider.toggleFavorit(d),
            );
          },
        ),
      ),
    ];
  }
}
