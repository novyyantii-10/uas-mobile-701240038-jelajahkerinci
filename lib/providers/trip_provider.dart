import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/destinasi_model.dart';
import '../models/rencana_trip_model.dart';
import '../services/database_helper.dart';
import '../services/lokasi_service.dart';

/// TripProvider = "otak" aplikasi (state management dengan Provider).
///
/// Cara kerja ChangeNotifier:
/// 1. Data disimpan di variabel private (diawali _).
/// 2. Halaman membaca data lewat getter + `context.watch<TripProvider>()`.
/// 3. Saat data berubah, panggil `notifyListeners()`
///    -> semua halaman yang watch otomatis di-build ulang.
///
/// Status UI dipisah per bagian: isLoading..., error..., dan is...Empty.
class TripProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final LokasiService _lokasiService = LokasiService();

  static const List<String> daftarKategori = [
    'Semua', 'Favorit', 'Gunung', 'Danau', 'Air Terjun', 'Kebun Teh', 'Budaya/Kuliner',
  ];

  // ===================== STATE DESTINASI =====================
  List<DestinasiModel> _semuaDestinasi = [];
  bool _isLoadingDestinasi = false;
  String? _errorDestinasi;
  String _kataKunci = '';
  String _kategoriTerpilih = 'Semua';

  List<DestinasiModel> get semuaDestinasi => List.unmodifiable(_semuaDestinasi);
  bool get isLoadingDestinasi => _isLoadingDestinasi;
  String? get errorDestinasi => _errorDestinasi;
  String get kataKunci => _kataKunci;
  String get kategoriTerpilih => _kategoriTerpilih;

  /// Hasil pencarian + filter kategori (dihitung setiap kali diminta).
  List<DestinasiModel> get destinasiTampil {
    final kunci = _kataKunci.toLowerCase().trim();
    return _semuaDestinasi.where((d) {
      final cocokKategori = switch (_kategoriTerpilih) {
        'Semua' => true,
        'Favorit' => d.isFavorit,
        _ => d.kategori == _kategoriTerpilih,
      };
      final cocokKunci = kunci.isEmpty ||
          d.nama.toLowerCase().contains(kunci) ||
          d.kecamatan.toLowerCase().contains(kunci) ||
          d.kategori.toLowerCase().contains(kunci);
      return cocokKategori && cocokKunci;
    }).toList();
  }

  bool get isDestinasiEmpty =>
      !_isLoadingDestinasi && _errorDestinasi == null && destinasiTampil.isEmpty;

  // ===================== STATE RENCANA TRIP =====================
  List<RencanaTripModel> _daftarRencana = [];
  bool _isLoadingRencana = false;
  String? _errorRencana;

  List<RencanaTripModel> get daftarRencana => List.unmodifiable(_daftarRencana);
  bool get isLoadingRencana => _isLoadingRencana;
  String? get errorRencana => _errorRencana;
  bool get isRencanaEmpty =>
      !_isLoadingRencana && _errorRencana == null && _daftarRencana.isEmpty;
  int get totalBudget => _daftarRencana.fold(0, (total, r) => total + r.estimasiBudget);

  // ===================== STATE LOKASI =====================
  Position? _posisiSaya;
  bool _isLoadingLokasi = false;
  String? _errorLokasi;

  Position? get posisiSaya => _posisiSaya;
  bool get isLoadingLokasi => _isLoadingLokasi;
  String? get errorLokasi => _errorLokasi;

  /// Jarak (meter) dari posisi pengguna ke destinasi; null jika lokasi belum ada.
  double? jarakKe(DestinasiModel d) {
    final posisi = _posisiSaya;
    if (posisi == null) {
      return null;
    }
    return _lokasiService.hitungJarakMeter(
      latAwal: posisi.latitude,
      lngAwal: posisi.longitude,
      latTujuan: d.latitude,
      lngTujuan: d.longitude,
    );
  }

  /// Destinasi diurutkan dari yang paling dekat.
  List<DestinasiModel> get destinasiTerdekat {
    if (_posisiSaya == null) {
      return [];
    }
    final hasil = List<DestinasiModel>.from(_semuaDestinasi);
    hasil.sort((a, b) => jarakKe(a)!.compareTo(jarakKe(b)!));
    return hasil;
  }

  // ===================== AKSI: MUAT DATA =====================

  Future<void> muatSemuaData() async {
    await Future.wait([muatDestinasi(), muatRencana()]);
  }

  Future<void> muatDestinasi() async {
    _isLoadingDestinasi = true;
    _errorDestinasi = null;
    notifyListeners(); // UI menampilkan loading

    try {
      _semuaDestinasi = await _db.getAllDestinasi();
    } catch (e) {
      _errorDestinasi = 'Gagal memuat data destinasi. ($e)';
    } finally {
      _isLoadingDestinasi = false;
      notifyListeners(); // UI menampilkan data / error
    }
  }

  void cari(String kataKunci) {
    _kataKunci = kataKunci;
    notifyListeners();
  }

  void pilihKategori(String kategori) {
    _kategoriTerpilih = kategori;
    notifyListeners();
  }

  void resetFilter() {
    _kataKunci = '';
    _kategoriTerpilih = 'Semua';
    notifyListeners();
  }

  DestinasiModel? cariDestinasiById(int? id) {
    for (final d in _semuaDestinasi) {
      if (d.id == id) {
        return d;
      }
    }
    return null;
  }

  /// Wishlist: simpan/hapus dari favorit.
  Future<void> toggleFavorit(DestinasiModel destinasi) async {
    final id = destinasi.id;
    if (id == null) {
      return;
    }
    final statusBaru = !destinasi.isFavorit;
    await _db.updateFavorit(id, statusBaru);
    _semuaDestinasi = _semuaDestinasi
        .map((d) => d.id == id ? d.copyWith(isFavorit: statusBaru) : d)
        .toList();
    notifyListeners();
  }

  // ===================== AKSI: CRUD RENCANA =====================

  Future<void> muatRencana() async {
    _isLoadingRencana = true;
    _errorRencana = null;
    notifyListeners();

    try {
      _daftarRencana = await _db.getAllRencana();
    } catch (e) {
      _errorRencana = 'Gagal memuat rencana trip. ($e)';
    } finally {
      _isLoadingRencana = false;
      notifyListeners();
    }
  }

  /// CREATE. Mengembalikan true jika berhasil.
  Future<bool> tambahRencana(RencanaTripModel rencana) async {
    try {
      final idBaru = await _db.insertRencana(rencana);
      _daftarRencana = [..._daftarRencana, rencana.copyWith(id: idBaru)];
      _urutkanRencana();
      notifyListeners();
      return true;
    } catch (e) {
      _errorRencana = 'Gagal menyimpan rencana. ($e)';
      notifyListeners();
      return false;
    }
  }

  /// UPDATE.
  Future<bool> ubahRencana(RencanaTripModel rencana) async {
    try {
      await _db.updateRencana(rencana);
      _daftarRencana =
          _daftarRencana.map((r) => r.id == rencana.id ? rencana : r).toList();
      _urutkanRencana();
      notifyListeners();
      return true;
    } catch (e) {
      _errorRencana = 'Gagal memperbarui rencana. ($e)';
      notifyListeners();
      return false;
    }
  }

  /// DELETE.
  Future<bool> hapusRencana(int id) async {
    try {
      await _db.deleteRencana(id);
      _daftarRencana = _daftarRencana.where((r) => r.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorRencana = 'Gagal menghapus rencana. ($e)';
      notifyListeners();
      return false;
    }
  }

  void _urutkanRencana() {
    _daftarRencana.sort((a, b) => a.tanggalRencana.compareTo(b.tanggalRencana));
  }

  // ===================== AKSI: LOKASI GPS =====================

  Future<void> ambilLokasiSaya() async {
    _isLoadingLokasi = true;
    _errorLokasi = null;
    notifyListeners();

    try {
      _posisiSaya = await _lokasiService.ambilPosisiSaatIni();
    } on LokasiException catch (e) {
      _errorLokasi = e.pesan;
    } catch (_) {
      _errorLokasi = 'Terjadi kesalahan saat membaca lokasi.';
    } finally {
      _isLoadingLokasi = false;
      notifyListeners();
    }
  }
}
