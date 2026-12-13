import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/trip_provider.dart';
import 'screens/main_screen.dart';
import 'utils/app_theme.dart';

/// Titik awal aplikasi.
/// ChangeNotifierProvider dipasang PALING ATAS agar TripProvider
/// bisa diakses oleh semua halaman (Beranda, Detail, Terdekat, Rencana, Form).
void main() {
  WidgetsFlutterBinding.ensureInitialized(); // wajib sebelum memakai plugin (sqflite)
  runApp(
    ChangeNotifierProvider(
      // `..muatSemuaData()` = buat provider lalu langsung muat data dari SQLite.
      create: (_) => TripProvider()..muatSemuaData(),
      child: const JelajahKerinciApp(),
    ),
  );
}

class JelajahKerinciApp extends StatelessWidget {
  const JelajahKerinciApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JelajahKerinci',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.tema, // Material 3 (lihat utils/app_theme.dart)
      home: const MainScreen(),
    );
  }
}
