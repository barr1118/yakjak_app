import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/globals.dart';
import '../data/mock_data.dart';
import '../models/place.dart';
import '../widgets/login_dialog.dart';
import '../utils/translations.dart';
import 'detail_page.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Set<String> _favoritePlaces = {};
  StreamSubscription? _userSub;
  StreamSubscription? _favSub;

  @override
  void initState() {
    super.initState();
    _userSub = authService.userStream.listen((user) {
      _favSub?.cancel();
      if (user != null) {
        _favSub = firestoreService.getUserFavoritesStream(user.uid).listen((favorites) {
          if (mounted) {
            setState(() {
              _favoritePlaces = favorites;
            });
          }
        });
      } else {
        if (mounted) {
          setState(() {
            _favoritePlaces = {};
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _userSub?.cancel();
    _favSub?.cancel();
    super.dispose();
  }

  void _showEditUsernameDialog(BuildContext context, String currentName) {
    final TextEditingController _controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF271e0c),
          title: Text(
            'Edit Username',
            style: GoogleFonts.lexend(color: const Color(0xFFf1e1c3)),
          ),
          content: TextField(
            controller: _controller,
            style: GoogleFonts.lexend(color: const Color(0xFFf1e1c3)),
            decoration: const InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF45483f)),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFea580c)),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal', style: GoogleFonts.lexend(color: const Color(0xFF8f9287))),
            ),
            TextButton(
              onPressed: () async {
                final newName = _controller.text.trim();
                if (newName.isNotEmpty) {
                  try {
                    await authService.currentUser?.updateDisplayName(newName);
                    setState(() {});
                  } catch (e) {
                    print(e);
                  }
                }
                Navigator.pop(context);
              },
              child: Text('Simpan', style: GoogleFonts.lexend(color: const Color(0xFFea580c))),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = authService.currentUser;
    final lang = appLanguage.value;

    final List<Place> favoriteList = mockPlaces.where((place) => _favoritePlaces.contains(place.name)).toList();

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            translate(lang, 'nav_profile'),
            style: GoogleFonts.lexend(fontWeight: FontWeight.bold, color: const Color(0xFFf1e1c3)),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1.0),
            child: Container(color: const Color(0xFF45483f), height: 1.0),
          ),
        ),
        body: _buildUnauthenticatedView(),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section with Gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFea580c), // Orange gradient top
                    Color(0xFF140d01), // Dark background bottom
                  ],
                  stops: [0.0, 1.0],
                ),
              ),
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 56, left: 24, right: 24, bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: const Color(0xFF322915),
                        backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                        child: user.photoURL == null ? const Icon(Icons.person, size: 40, color: Color(0xFFf1e1c3)) : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          user.displayName ?? 'Guest',
                          style: GoogleFonts.lexend(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                        ),
                        onPressed: () {
                          _showEditUsernameDialog(context, user.displayName ?? 'Guest');
                        },
                        child: Text(
                          'Edit',
                          style: GoogleFonts.lexend(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.settings, color: Colors.white),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.more_vert, color: Colors.white),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // "Lokasi Favorit" Section
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lokasi Favorit',
                    style: GoogleFonts.lexend(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (favoriteList.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32.0),
                      child: Text(
                        'Belum ada lokasi favorit.',
                        style: GoogleFonts.lexend(color: const Color(0xFF8f9287)),
                      ),
                    )
                  else ...[
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: favoriteList.length,
                      itemBuilder: (context, index) {
                        return _buildFavoriteSpotifyStyle(favoriteList[index], lang);
                      },
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        ),
                        onPressed: () {},
                        child: Text(
                          'Lihat semua lokasi favorit',
                          style: GoogleFonts.lexend(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 48),
                  Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.logout, size: 20, color: Color(0xFF8f9287)),
                      label: Text(
                        'Logout',
                        style: GoogleFonts.lexend(color: const Color(0xFF8f9287), fontWeight: FontWeight.bold),
                      ),
                      onPressed: () async {
                        await authService.signOut();
                        Navigator.pop(context); // Optionally close profile on logout
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteSpotifyStyle(Place place, String lang) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailPage(place: place)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(
                place.image,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: GoogleFonts.lexend(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    translate(lang, place.category),
                    style: GoogleFonts.lexend(
                      color: const Color(0xFF8f9287),
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnauthenticatedView() {
    final lang = appLanguage.value;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_off, size: 80, color: Color(0xFF8f9287)),
          const SizedBox(height: 16),
          Text(
            translate(lang, 'Please login to view profile'),
            style: GoogleFonts.lexend(fontSize: 16, color: const Color(0xFF8f9287)),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFbbcca3),
              foregroundColor: const Color(0xFF273417),
            ),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => LoginDialog(authService: authService),
              );
            },
            child: Text(
              translate(lang, 'Login'),
              style: GoogleFonts.lexend(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
