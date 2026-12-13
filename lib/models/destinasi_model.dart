/// Class model untuk SATU destinasi wisata.
/// - Semua field `final` (immutable): data tidak diubah langsung,
///   tapi dibuat salinan baru lewat `copyWith`.
/// - `fromMap` = mengubah baris tabel SQLite (Map) menjadi objek Dart.
/// - `toMap`   = mengubah objek Dart menjadi Map agar bisa disimpan ke SQLite.
class DestinasiModel {
  final int? id; // nullable: data baru belum punya id (dibuat otomatis SQLite)
  final String nama;
  final String kategori;
  final String kecamatan;
  final String deskripsi;
  final int estimasiBiaya; // rupiah per orang
  final String jamBuka;
  final List<String> fasilitas;
  final String imageAsset; // contoh: assets/images/gunung_kerinci.jpg
  final double rating;
  final double latitude; // dipakai untuk hitung jarak & rute Google Maps
  final double longitude;
  final bool isFavorit; // wishlist pengguna

  const DestinasiModel({
    this.id,
    required this.nama,
    required this.kategori,
    required this.kecamatan,
    required this.deskripsi,
    required this.estimasiBiaya,
    required this.jamBuka,
    required this.fasilitas,
    required this.imageAsset,
    required this.rating,
    required this.latitude,
    required this.longitude,
    this.isFavorit = false,
  });

  factory DestinasiModel.fromMap(Map<String, dynamic> map) {
    // Di SQLite fasilitas disimpan sebagai teks "Parkir,Toilet,Warung"
    final fasilitasTeks = map['fasilitas'] as String? ?? '';
    return DestinasiModel(
      id: map['id'] as int?,
      nama: map['nama'] as String? ?? '',
      kategori: map['kategori'] as String? ?? '',
      kecamatan: map['kecamatan'] as String? ?? '',
      deskripsi: map['deskripsi'] as String? ?? '',
      estimasiBiaya: (map['estimasi_biaya'] as num?)?.toInt() ?? 0,
      jamBuka: map['jam_buka'] as String? ?? '-',
      fasilitas: fasilitasTeks
          .split(',')
          .map((f) => f.trim())
          .where((f) => f.isNotEmpty)
          .toList(),
      imageAsset: map['image_asset'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      // SQLite tidak punya tipe boolean, jadi disimpan 1 (true) / 0 (false)
      isFavorit: (map['is_favorit'] as num?)?.toInt() == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'kategori': kategori,
      'kecamatan': kecamatan,
      'deskripsi': deskripsi,
      'estimasi_biaya': estimasiBiaya,
      'jam_buka': jamBuka,
      'fasilitas': fasilitas.join(','),
      'image_asset': imageAsset,
      'rating': rating,
      'latitude': latitude,
      'longitude': longitude,
      'is_favorit': isFavorit ? 1 : 0,
    };
  }

  /// Membuat salinan objek dengan sebagian nilai diganti.
  DestinasiModel copyWith({bool? isFavorit}) {
    return DestinasiModel(
      id: id,
      nama: nama,
      kategori: kategori,
      kecamatan: kecamatan,
      deskripsi: deskripsi,
      estimasiBiaya: estimasiBiaya,
      jamBuka: jamBuka,
      fasilitas: fasilitas,
      imageAsset: imageAsset,
      rating: rating,
      latitude: latitude,
      longitude: longitude,
      isFavorit: isFavorit ?? this.isFavorit,
    );
  }
}
