import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/rencana_trip_model.dart';
import '../providers/trip_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatter.dart';
import '../widgets/state_view.dart';
import 'form_rencana_screen.dart';

/// HALAMAN 4 – Rencana Trip Saya (READ, serta akses ke UPDATE & DELETE).
class RencanaTripScreen extends StatelessWidget {
  const RencanaTripScreen({super.key});

  /// Membuka form. Jika `rencana` diisi -> mode EDIT, jika null -> mode TAMBAH.
  void _bukaForm(BuildContext context, {RencanaTripModel? rencana}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormRencanaScreen(rencana: rencana)),
    );
  }

  /// DELETE dengan dialog konfirmasi (AlertDialog) terlebih dahulu.
  Future<void> _konfirmasiHapus(BuildContext context, RencanaTripModel rencana) async {
    final provider = context.read<TripProvider>(); // read = ambil tanpa "berlangganan"
    final messenger = ScaffoldMessenger.of(context);

    // showDialog mengembalikan nilai dari Navigator.pop(dialogContext, nilai)
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded, size: 36),
        title: const Text('Hapus rencana ini?'),
        content: Text(
          'Rencana ke ${rencana.namaDestinasi} pada '
          '${formatTanggal(rencana.tanggalRencana)} akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    // Data hanya dihapus jika pengguna menekan "Hapus" (bukan Batal / tap di luar)
    if (yakin != true) {
      return;
    }
    final id = rencana.id;
    if (id == null) {
      return;
    }
    final berhasil = await provider.hapusRencana(id);
    messenger.showSnackBar(SnackBar(
      content: Text(berhasil ? 'Rencana dihapus.' : 'Rencana gagal dihapus. Coba lagi.'),
    ));
  }

  /// READ detail: bottom sheet berisi data lengkap satu rencana.
  void _lihatDetail(BuildContext context, RencanaTripModel r) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.namaDestinasi,
                  style: Theme.of(sheetContext)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              _BarisDetail(Icons.event_rounded, 'Tanggal', formatTanggal(r.tanggalRencana)),
              _BarisDetail(Icons.groups_rounded, 'Jumlah orang', '${r.jumlahOrang} orang'),
              _BarisDetail(Icons.account_balance_wallet_rounded, 'Estimasi budget',
                  formatRupiah(r.estimasiBudget)),
              _BarisDetail(Icons.person_rounded, 'Budget per orang',
                  formatRupiah(r.budgetPerOrang)),
              _BarisDetail(Icons.sticky_note_2_outlined, 'Catatan',
                  r.catatan.isEmpty ? '-' : r.catatan),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rencana trip saya', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null, // halaman ini bisa tampil 2x (tab & push), cegah konflik Hero
        onPressed: () => _bukaForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah rencana'),
      ),
      body: _bangunIsi(context, provider),
    );
  }

  Widget _bangunIsi(BuildContext context, TripProvider provider) {
    if (provider.isLoadingRencana) {
      return const LoadingView(pesan: 'Memuat rencana trip...');
    }
    if (provider.errorRencana != null && provider.daftarRencana.isEmpty) {
      return StateView(
        isError: true,
        ikon: Icons.error_outline_rounded,
        judul: 'Rencana gagal dimuat',
        pesan: provider.errorRencana!,
        labelAksi: 'Coba lagi',
        onAksi: provider.muatRencana,
      );
    }
    if (provider.isRencanaEmpty) {
      return StateView(
        ikon: Icons.luggage_outlined,
        judul: 'Belum ada rencana trip',
        pesan: 'Buat rencana pertama Anda, misalnya mendaki Gunung Kerinci akhir pekan ini.',
        labelAksi: 'Buat rencana',
        onAksi: () => _bukaForm(context),
      );
    }

    final daftar = provider.daftarRencana;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        // Ringkasan
        Container(
          padding: const EdgeInsets.all(18),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppTheme.hijauTeh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(child: _Ringkasan(label: 'Total rencana', nilai: '${daftar.length} trip')),
              Expanded(
                child: _Ringkasan(label: 'Total budget', nilai: formatRupiah(provider.totalBudget)),
              ),
            ],
          ),
        ),
        for (final r in daftar)
          _KartuRencana(
            rencana: r,
            onTap: () => _lihatDetail(context, r),
            onEdit: () => _bukaForm(context, rencana: r),
            onHapus: () => _konfirmasiHapus(context, r),
          ),
      ],
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.label, required this.nilai});
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 4),
        Text(nilai,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _KartuRencana extends StatelessWidget {
  const _KartuRencana({
    required this.rencana,
    required this.onTap,
    required this.onEdit,
    required this.onHapus,
  });

  final RencanaTripModel rencana;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final status = labelHitungMundur(rencana.tanggalRencana);
    final selesai = status == 'Selesai';
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              // Kotak tanggal
              Container(
                width: 60,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selesai ? const Color(0xFFE4E7E3) : const Color(0xFFDCEBE2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text('${rencana.tanggalRencana.day}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.hijauTeh)),
                    Text(bulanSingkat(rencana.tanggalRencana),
                        style: const TextStyle(color: AppTheme.hijauTeh)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rencana.namaDestinasi,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      '${rencana.jumlahOrang} orang, ${formatRupiah(rencana.estimasiBudget)}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: selesai ? const Color(0xFFE4E7E3) : AppTheme.mentari,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(status,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Pilihan',
                onSelected: (aksi) {
                  if (aksi == 'edit') {
                    onEdit();
                  } else {
                    onHapus();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Ubah')),
                  ),
                  PopupMenuItem(
                    value: 'hapus',
                    child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Hapus')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarisDetail extends StatelessWidget {
  const _BarisDetail(this.ikon, this.label, this.nilai);
  final IconData ikon;
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, size: 20, color: AppTheme.hijauTeh),
          const SizedBox(width: 12),
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(nilai, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
