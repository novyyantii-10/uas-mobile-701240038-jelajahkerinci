/// Kumpulan aturan validasi form.
/// Dipisah ke file sendiri agar bisa dipakai ulang DAN diuji (lihat test/).
/// Aturan: kembalikan `null` jika valid, atau teks pesan error jika tidak.
class Validator {
  Validator._();

  static String? wajibIsi(String? nilai, String namaField) {
    if (nilai == null || nilai.trim().isEmpty) {
      return '$namaField wajib diisi';
    }
    if (nilai.trim().length < 3) {
      return '$namaField minimal 3 karakter';
    }
    return null;
  }

  static String? angkaPositif(String? nilai, String namaField, {int? maksimal}) {
    if (nilai == null || nilai.trim().isEmpty) {
      return '$namaField wajib diisi';
    }
    final angka = int.tryParse(nilai.trim());
    if (angka == null) {
      return '$namaField harus berupa angka';
    }
    if (angka <= 0) {
      return '$namaField harus lebih dari 0';
    }
    if (maksimal != null && angka > maksimal) {
      return '$namaField maksimal $maksimal';
    }
    return null;
  }

  /// Catatan bersifat opsional, tapi jika diisi minimal 5 karakter.
  static String? catatan(String? nilai) {
    final teks = nilai?.trim() ?? '';
    if (teks.isEmpty) {
      return null;
    }
    if (teks.length < 5) {
      return 'Catatan terlalu singkat (minimal 5 karakter)';
    }
    return null;
  }
}
