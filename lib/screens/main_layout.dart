import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/translations.dart';
import '../core/globals.dart';
import 'home_page.dart';
import 'profile_page.dart';

class MainLayout extends StatefulWidget {
  @override
  _MainLayoutState createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final lang = appLanguage.value;

    final List<Widget> pages = [
      HomePage(),
      Center(child: Text(translate(lang, 'map_coming_soon'))),
      Center(child: Text(translate(lang, 'offline_coming_soon'))),
      ProfilePage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color(0xFF45483f),
              width: 1,
            ), // Outline Variant
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: const Color(0xFF140d01), // Surface Container Lowest
          selectedItemColor: const Color(0xFFbbcca3), // Primary
          unselectedItemColor: const Color(0xFF8f9287), // Outline
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: true,
          selectedLabelStyle: GoogleFonts.lexend(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
          unselectedLabelStyle: GoogleFonts.lexend(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.explore),
              label: translate(lang, 'nav_explore'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.map),
              label: translate(lang, 'nav_map'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.download_for_offline),
              label: translate(lang, 'nav_offline'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person),
              label: translate(lang, 'nav_profile'),
            ),
          ],
        ),
      ),
    );
  }
}
