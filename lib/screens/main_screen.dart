import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'rencana_trip_screen.dart';
import 'terdekat_screen.dart';

/// Kerangka utama dengan NavigationBar (Material 3) di bawah.
/// IndexedStack menjaga setiap tab tetap "hidup" saat berpindah tab.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _indeksTab = 0;

  static const List<Widget> _halaman = [
    HomeScreen(),
    TerdekatScreen(),
    RencanaTripScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indeksTab,
        // HeroMode: animasi Hero hanya aktif di tab yang sedang terlihat
        children: [
          for (var i = 0; i < _halaman.length; i++)
            HeroMode(enabled: i == _indeksTab, child: _halaman[i]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (i) => setState(() => _indeksTab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Jelajah',
          ),
          NavigationDestination(
            icon: Icon(Icons.near_me_outlined),
            selectedIcon: Icon(Icons.near_me),
            label: 'Terdekat',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Rencana',
          ),
        ],
      ),
    );
  }
}
