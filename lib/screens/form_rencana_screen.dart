import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/destinasi_model.dart';
import '../models/rencana_trip_model.dart';
import '../providers/trip_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatter.dart';
import '../utils/kategori_util.dart';
import '../utils/validator.dart';

/// HALAMAN 5 – Form Tambah / Edit Rencana Trip (CREATE & UPDATE).
/// - `rencana` diisi  -> mode EDIT (field terisi data lama)
/// - `rencana` null   -> mode TAMBAH
/// - `destinasi` diisi (dari halaman Detail) -> nama destinasi terisi otomatis
class FormRencanaScreen extends StatefulWidget {
  const FormRencanaScreen({super.key, this.rencana, this.destinasi});

  final RencanaTripModel? rencana;
  final DestinasiModel? destinasi;

  @override
  State<FormRencanaScreen> createState() => _FormRencanaScreenState();
}

class _FormRencanaScreenState extends State<FormRencanaScreen> {
  // Kunci untuk memanggil validate() pada seluruh field di dalam Form
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _tanggalController;
  late final TextEditingController _jumlahController;
  late final TextEditingController _budgetController;
  late final TextEditingController _catatanController;

  DateTime? _tanggalTerpilih;
  int? _destinasiId;
  bool _sedangMenyimpan = false;

  bool get _modeEdit => widget.rencana != null;

  @override
  void initState() {
    super.initState();
    final lama = widget.rencana;
    _destinasiId = lama?.destinasiId ?? widget.destinasi?.id;
    _tanggalTerpilih = lama?.tanggalRencana;

    _namaController =
        TextEditingController(text: lama?.namaDestinasi ?? widget.destinasi?.nama ?? '');
    _tanggalController = TextEditingController(
        text: _tanggalTerpilih == null ? '' : formatTanggal(_tanggalTerpilih!));
    _jumlahController = TextEditingController(text: lama?.jumlahOrang.toString() ?? '');
    _budgetController = TextEditingController(text: lama?.estimasiBudget.toString() ?? '');
    _catatanController = TextEditingController(text: lama?.catatan ?? '');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _tanggalController.dispose();
    _jumlahController.dispose();
    _budgetController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final awal = _tanggalTerpilih ?? hariIni;
    // Saat edit rencana lama, tanggal lama tetap boleh dipertahankan
    final batasAwal = awal.isBefore(hariIni) ? awal : hariIni;

    final hasil = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: batasAwal,
      lastDate: hariIni.add(const Duration(days: 730)),
      helpText: 'Pilih tanggal kunjungan',
    );
    if (hasil == null || !mounted) {
      return;
    }
    setState(() {
      _tanggalTerpilih = hasil;
      _tanggalController.text = formatTanggal(hasil);
    });
  }

  /// Memilih destinasi dari katalog (bottom sheet).
  Future<void> _pilihDariKatalog() async {
    final daftar = context.read<TripProvider>().semuaDestinasi;
    final terpilih = await showModalBottomSheet<DestinasiModel>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final d in daftar)
              ListTile(
                leading: Icon(KategoriUtil.ikon(d.kategori), color: KategoriUtil.warna(d.kategori)),
                title: Text(d.nama),
                subtitle: Text('Kec. ${d.kecamatan}'),
                onTap: () => Navigator.pop(sheetContext, d),
              ),
          ],
        ),
      ),
    );
    if (terpilih == null || !mounted) {
      return;
    }
    setState(() {
      _destinasiId = terpilih.id;
      _namaController.text = terpilih.nama;
    });
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus(); // tutup keyboard
    // validate() menjalankan SEMUA validator; jika ada yang gagal -> berhenti
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    // Ambil objek yang butuh context SEBELUM await
    final provider = context.read<TripProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _sedangMenyimpan = true);

    final data = RencanaTripModel(
      id: widget.rencana?.id, // null saat tambah, terisi saat edit
      destinasiId: _destinasiId,
      namaDestinasi: _namaController.text.trim(),
      tanggalRencana: _tanggalTerpilih!,
      jumlahOrang: int.parse(_jumlahController.text.trim()),
      estimasiBudget: int.parse(_budgetController.text.trim()),
      catatan: _catatanController.text.trim(),
      createdAt: widget.rencana?.createdAt ?? DateTime.now(),
    );

    final berhasil =
        _modeEdit ? await provider.ubahRencana(data) : await provider.tambahRencana(data);

    if (!mounted) {
      return;
    }
    setState(() => _sedangMenyimpan = false);

    if (berhasil) {
      messenger.showSnackBar(SnackBar(
        content: Text(_modeEdit ? 'Rencana diperbarui.' : 'Rencana trip tersimpan.'),
      ));
      navigator.pop(true); // kembali ke halaman sebelumnya
    } else {
      messenger.showSnackBar(SnackBar(
        content: Text(provider.errorRencana ?? 'Rencana gagal disimpan.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinasi = widget.destinasi;
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeEdit ? 'Ubah rencana trip' : 'Rencana trip baru',
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Form(
        key: _formKey,
        // Pesan error muncul langsung setelah pengguna mulai mengetik
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _namaController,
              textCapitalization: TextCapitalization.words,
              decoration: AppTheme.dekorasiInput(
                label: 'Nama destinasi',
                ikon: Icons.landscape_outlined,
                hint: 'Contoh: Danau Gunung Tujuh',
                suffix: IconButton(
                  tooltip: 'Pilih dari katalog',
                  icon: const Icon(Icons.list_alt_rounded),
                  onPressed: _pilihDariKatalog,
                ),
              ),
              validator: (v) => Validator.wajibIsi(v, 'Nama destinasi'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tanggalController,
              readOnly: true, // tidak bisa diketik, harus lewat date picker
              onTap: _pilihTanggal,
              decoration: AppTheme.dekorasiInput(
                label: 'Tanggal rencana',
                ikon: Icons.event_outlined,
                hint: 'Ketuk untuk memilih tanggal',
              ),
              validator: (_) =>
                  _tanggalTerpilih == null ? 'Tanggal rencana wajib dipilih' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jumlahController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly], // hanya angka
              decoration: AppTheme.dekorasiInput(
                label: 'Jumlah orang',
                ikon: Icons.groups_outlined,
                hint: 'Contoh: 4',
              ),
              validator: (v) => Validator.angkaPositif(v, 'Jumlah orang', maksimal: 100),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: AppTheme.dekorasiInput(
                label: 'Estimasi budget total',
                ikon: Icons.account_balance_wallet_outlined,
                prefix: 'Rp ',
                hint: '500000',
                helper: destinasi == null
                    ? 'Termasuk tiket, transport, dan makan'
                    : 'Tiket ${destinasi.nama}: ${formatRupiah(destinasi.estimasiBiaya)} per orang',
              ),
              validator: (v) =>
                  Validator.angkaPositif(v, 'Estimasi budget', maksimal: 100000000),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _catatanController,
              maxLines: 4,
              maxLength: 300,
              decoration: AppTheme.dekorasiInput(
                label: 'Catatan perlengkapan (opsional)',
                ikon: Icons.backpack_outlined,
                hint: 'Jaket tebal, senter, jas hujan...',
              ),
              validator: Validator.catatan,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: _sedangMenyimpan ? null : _simpan,
              icon: _sedangMenyimpan
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(_modeEdit ? 'Simpan perubahan' : 'Simpan rencana'),
            ),
          ],
        ),
      ),
    );
  }
}
