/// Fungsi bantu untuk memformat angka, tanggal, dan jarak
/// tanpa package tambahan (lebih ringan & mudah dijelaskan).

const List<String> _namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// 250000 -> "Rp 250.000", 0 -> "Gratis"
String formatRupiah(int angka) {
  if (angka <= 0) {
    return 'Gratis';
  }
  final teks = angka.toString();
  final hasil = StringBuffer();
  for (var i = 0; i < teks.length; i++) {
    final sisaDigit = teks.length - i;
    hasil.write(teks[i]);
    // beri titik setiap 3 digit dari belakang
    if (sisaDigit > 1 && sisaDigit % 3 == 1) {
      hasil.write('.');
    }
  }
  return 'Rp $hasil';
}

/// DateTime(2026, 12, 24) -> "24 Desember 2026"
String formatTanggal(DateTime t) => '${t.day} ${_namaBulan[t.month - 1]} ${t.year}';

/// DateTime(2026, 12, 24) -> "Des"
String bulanSingkat(DateTime t) => _namaBulan[t.month - 1].substring(0, 3);

/// 850 -> "850 m", 12345 -> "12.3 km"
String formatJarak(double meter) {
  if (meter < 1000) {
    return '${meter.round()} m';
  }
  return '${(meter / 1000).toStringAsFixed(1)} km';
}

/// Label hitung mundur: "Hari ini", "H-5", atau "Selesai"
String labelHitungMundur(DateTime tanggal) {
  final sekarang = DateTime.now();
  final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
  final target = DateTime(tanggal.year, tanggal.month, tanggal.day);
  final selisih = target.difference(hariIni).inDays;
  if (selisih < 0) {
    return 'Selesai';
  }
  if (selisih == 0) {
    return 'Hari ini';
  }
  return 'H-$selisih';
}
