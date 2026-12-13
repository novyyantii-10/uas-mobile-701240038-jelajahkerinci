import 'package:flutter/material.dart';

/// Memetakan nama kategori ke ikon dan warna.
/// Memakai `switch expression` (fitur Dart 3).
class KategoriUtil {
  KategoriUtil._();

  static IconData ikon(String kategori) => switch (kategori) {
        'Gunung' => Icons.terrain_rounded,
        'Danau' => Icons.water_rounded,
        'Air Terjun' => Icons.waves_rounded,
        'Kebun Teh' => Icons.eco_rounded,
        'Budaya/Kuliner' => Icons.festival_rounded,
        'Favorit' => Icons.favorite_rounded,
        _ => Icons.explore_rounded,
      };

  static Color warna(String kategori) => switch (kategori) {
        'Gunung' => const Color(0xFF5B4B3A),
        'Danau' => const Color(0xFF2E6F8E),
        'Air Terjun' => const Color(0xFF3C8D93),
        'Kebun Teh' => const Color(0xFF3E7B3A),
        'Budaya/Kuliner' => const Color(0xFFA0522D),
        _ => const Color(0xFF1F4D3A),
      };
}
