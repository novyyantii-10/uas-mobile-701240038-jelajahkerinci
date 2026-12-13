/// Class model untuk data RENCANA TRIP (data yang di-CRUD).
/// Tanggal disimpan ke SQLite sebagai teks ISO-8601,
/// contoh: "2026-12-24T00:00:00.000".
class RencanaTripModel {
  final int? id;
  final int? destinasiId; // relasi ke tabel destinasi (boleh null)
  final String namaDestinasi;
  final DateTime tanggalRencana;
  final int jumlahOrang;
  final int estimasiBudget;
  final String catatan;
  final DateTime createdAt;

  const RencanaTripModel({
    this.id,
    this.destinasiId,
    required this.namaDestinasi,
    required this.tanggalRencana,
    required this.jumlahOrang,
    required this.estimasiBudget,
    this.catatan = '',
    required this.createdAt,
  });

  /// Getter hitungan: budget per orang (tidak disimpan di database).
  int get budgetPerOrang =>
      jumlahOrang == 0 ? 0 : (estimasiBudget / jumlahOrang).round();

  factory RencanaTripModel.fromMap(Map<String, dynamic> map) {
    return RencanaTripModel(
      id: map['id'] as int?,
      destinasiId: map['destinasi_id'] as int?,
      namaDestinasi: map['nama_destinasi'] as String? ?? '',
      tanggalRencana:
          DateTime.tryParse(map['tanggal_rencana'] as String? ?? '') ?? DateTime.now(),
      jumlahOrang: (map['jumlah_orang'] as num?)?.toInt() ?? 1,
      estimasiBudget: (map['estimasi_budget'] as num?)?.toInt() ?? 0,
      catatan: map['catatan'] as String? ?? '',
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'destinasi_id': destinasiId,
      'nama_destinasi': namaDestinasi,
      'tanggal_rencana': tanggalRencana.toIso8601String(),
      'jumlah_orang': jumlahOrang,
      'estimasi_budget': estimasiBudget,
      'catatan': catatan,
      'created_at': createdAt.toIso8601String(),
    };
  }

  RencanaTripModel copyWith({
    int? id,
    int? destinasiId,
    String? namaDestinasi,
    DateTime? tanggalRencana,
    int? jumlahOrang,
    int? estimasiBudget,
    String? catatan,
  }) {
    return RencanaTripModel(
      id: id ?? this.id,
      destinasiId: destinasiId ?? this.destinasiId,
      namaDestinasi: namaDestinasi ?? this.namaDestinasi,
      tanggalRencana: tanggalRencana ?? this.tanggalRencana,
      jumlahOrang: jumlahOrang ?? this.jumlahOrang,
      estimasiBudget: estimasiBudget ?? this.estimasiBudget,
      catatan: catatan ?? this.catatan,
      createdAt: createdAt,
    );
  }
}
