import 'package:flutter/material.dart';

/// Semua warna & gaya dikumpulkan di sini agar tampilan konsisten.
/// Palet diambil dari suasana Kerinci: hijau kebun teh, kabut dataran
/// tinggi, biru danau, dan kuning matahari pagi.
class AppTheme {
  AppTheme._(); // constructor private: class ini hanya berisi nilai static

  static const Color hijauTeh = Color(0xFF1F4D3A); // warna utama
  static const Color kabut = Color(0xFFEEF2EC); // latar belakang
  static const Color biruDanau = Color(0xFF2E6F8E);
  static const Color mentari = Color(0xFFE0A43B); // rating & sorotan
  static const Color batu = Color(0xFF2B2F2C); // teks utama

  static ThemeData get tema {
    final skema = ColorScheme.fromSeed(
      seedColor: hijauTeh,
      primary: hijauTeh,
      secondary: biruDanau,
      tertiary: mentari,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: kabut,
    );
  }

  /// Dekorasi standar untuk semua TextFormField di form.
  static InputDecoration dekorasiInput({
    required String label,
    required IconData ikon,
    String? hint,
    String? helper,
    String? prefix,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      helperMaxLines: 2,
      prefixText: prefix,
      prefixIcon: Icon(ikon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFD5DDD3)),
      ),
    );
  }
}
