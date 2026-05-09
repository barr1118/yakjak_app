import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/globals.dart';
import '../models/place.dart';
import '../data/mock_data.dart';
import '../utils/translations.dart';
import '../widgets/login_dialog.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/sort_bottom_sheet.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/featured_place_card.dart';
import '../widgets/nearby_place_card.dart';
import 'detail_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _searchQuery = '';
  Set<String> _selectedFilters = {};
  String? _selectedDifficultyFilter;
  double? _minRatingFilter;
  String _sortBy = 'none';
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

  void _handleFavoriteClick(String placeName) async {
    final user = authService.currentUser;
    if (user == null) {
      final success = await showDialog<bool>(
        context: context,
        builder: (context) => LoginDialog(authService: authService),
      );
      if (success != true) return; // Cancelled
    }

    final currentUser = authService.currentUser;
    if (currentUser != null) {
      final isFav = _favoritePlaces.contains(placeName);
      await firestoreService.toggleFavorite(currentUser.uid, placeName, isFav);
    }
  }

  Widget build(BuildContext context) {
    final lang = appLanguage.value;

    bool isSearchOrFilterActive = _searchQuery.isNotEmpty || 
                                  _selectedFilters.isNotEmpty || 
                                  _selectedDifficultyFilter != null || 
                                  _minRatingFilter != null;

    var filteredPlaces = mockPlaces.where((place) {
      final matchesSearch =
          place.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          place.description.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchesFilter = true;
      if (_selectedFilters.isNotEmpty) {
        bool matchesAny = false;
        if (_selectedFilters.contains('Beaches') && (place.category.toLowerCase().contains('coastal') || place.category.toLowerCase().contains('beach'))) {
          matchesAny = true;
        }
        if (_selectedFilters.contains('Mountains') && (place.category.toLowerCase().contains('mountain') || place.category.toLowerCase().contains('hill'))) {
          matchesAny = true;
        }
        if (_selectedFilters.contains('Waterfalls') && (place.category.toLowerCase().contains('waterfall') || place.category.toLowerCase().contains('air terjun'))) {
          matchesAny = true;
        }
        matchesFilter = matchesAny;
      }

      bool matchesDifficulty = true;
      if (_selectedDifficultyFilter != null && _selectedDifficultyFilter!.isNotEmpty) {
        matchesDifficulty = place.difficulty == _selectedDifficultyFilter;
      }

      bool matchesRating = true;
      if (_minRatingFilter != null) {
        matchesRating = place.rating >= _minRatingFilter!;
      }

      return matchesSearch && matchesFilter && matchesDifficulty && matchesRating;
    }).toList();

    if (_sortBy == 'rating_asc') {
      filteredPlaces.sort((a, b) => a.rating.compareTo(b.rating));
    } else if (_sortBy == 'rating_desc') {
      filteredPlaces.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sortBy == 'diff_asc') {
      int getDiff(String d) => d == 'Easy' ? 1 : d == 'Moderate' ? 2 : 3;
      filteredPlaces.sort((a, b) => getDiff(a.difficulty).compareTo(getDiff(b.difficulty)));
    } else if (_sortBy == 'diff_desc') {
      int getDiff(String d) => d == 'Easy' ? 1 : d == 'Moderate' ? 2 : 3;
      filteredPlaces.sort((a, b) => getDiff(b.difficulty).compareTo(getDiff(a.difficulty)));
    }

    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            final user = authService.currentUser;
            return GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: const Color(0xFF322915),
                  backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                  child: user?.photoURL == null ? const Icon(Icons.person, color: Color(0xFFf1e1c3), size: 20) : null,
                ),
              ),
            );
          },
        ),
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF1a1203),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Builder(
              builder: (context) {
                final user = authService.currentUser;
                return InkWell(
                  onTap: () {
                    Navigator.pop(context); // Close drawer
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilePage()));
                  },
                  child: Container(
                    padding: const EdgeInsets.only(top: 60, left: 16, right: 16, bottom: 24),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFF45483f), width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFF322915),
                          backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                          child: user?.photoURL == null ? const Icon(Icons.person, color: Color(0xFFf1e1c3), size: 32) : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.displayName ?? 'Guest',
                                style: GoogleFonts.lexend(
                                  color: const Color(0xFFf1e1c3),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Lihat profil',
                                style: GoogleFonts.lexend(
                                  color: const Color(0xFF8f9287),
                                  fontSize: 12,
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
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.language, color: Color(0xFFbbcca3)),
              title: Text(
                translate(lang, 'menu_language'),
                style: GoogleFonts.lexend(color: const Color(0xFFf1e1c3)),
              ),
              trailing: DropdownButton<String>(
                value: lang,
                dropdownColor: const Color(0xFF271e0c),
                style: GoogleFonts.lexend(color: const Color(0xFFf1e1c3)),
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'id', child: Text('Indonesia')),
                ],
                onChanged: (value) {
                  if (value != null) appLanguage.value = value;
                },
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search & Filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  // Baris 1: Pencarian (Search), Tombol Sort, Tombol Filter
                  Row(
                    children: [
                      // Kotak Pencarian
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3d341f),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFF45483f)),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              const Icon(Icons.search, color: Color(0xFF8f9287)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  onChanged: (value) {
                                    setState(() {
                                      _searchQuery = value;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: translate(lang, 'search_hint'),
                                    hintStyle: const TextStyle(
                                      color: Color(0xFF8f9287),
                                    ),
                                    border: InputBorder.none,
                                  ),
                                  style: GoogleFonts.lexend(
                                    color: const Color(0xFFf1e1c3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Tombol Sort (Compact)
                      _buildSortDropdown(lang),
                      
                      const SizedBox(width: 8),
                      
                      // Tombol Filter (Compact)
                      GestureDetector(
                        onTap: () {
                          showFilterBottomSheet(
                            context: context,
                            lang: lang,
                            initialDifficulty: _selectedDifficultyFilter,
                            initialRating: _minRatingFilter,
                            onApply: (diff, rating) {
                              setState(() {
                                _selectedDifficultyFilter = diff;
                                _minRatingFilter = rating;
                              });
                            },
                          );
                        },
                        child: Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: (_selectedDifficultyFilter != null || _minRatingFilter != null) 
                                ? const Color(0xFFea580c) 
                                : const Color(0xFF322915),
                            border: Border.all(color: const Color(0xFF45483f)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(Icons.tune, color: Color(0xFFf1e1c3), size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Baris 2: Kategori (Scrollable Horizontal)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        CategoryFilterChip(
                          icon: Icons.beach_access,
                          label: translate(lang, 'filter_beaches'),
                          isSelected: _selectedFilters.contains('Beaches'),
                          onTap: () {
                            setState(() {
                              if (_selectedFilters.contains('Beaches')) {
                                _selectedFilters.remove('Beaches');
                              } else {
                                _selectedFilters.add('Beaches');
                              }
                            });
                          },
                        ),
                        const SizedBox(width: 12),
                        CategoryFilterChip(
                          icon: Icons.landscape,
                          label: translate(lang, 'filter_mountains'),
                          isSelected: _selectedFilters.contains('Mountains'),
                          onTap: () {
                            setState(() {
                              if (_selectedFilters.contains('Mountains')) {
                                _selectedFilters.remove('Mountains');
                              } else {
                                _selectedFilters.add('Mountains');
                              }
                            });
                          },
                        ),
                        const SizedBox(width: 12),
                        CategoryFilterChip(
                          icon: Icons.water_drop,
                          label: translate(lang, 'filter_waterfalls'),
                          isSelected: _selectedFilters.contains('Waterfalls'),
                          onTap: () {
                            setState(() {
                              if (_selectedFilters.contains('Waterfalls')) {
                                _selectedFilters.remove('Waterfalls');
                              } else {
                                _selectedFilters.add('Waterfalls');
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  // Baris 3: Active Filter Chips (Muncul jika ada filter yang aktif)
                  if (_selectedDifficultyFilter != null || _minRatingFilter != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Container(
                        width: double.infinity,
                        alignment: Alignment.centerLeft,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              if (_minRatingFilter != null) ...[
                                _buildActiveFilterChip(
                                  label: '⭐ ${_minRatingFilter!.toStringAsFixed(1)}+',
                                  onRemove: () {
                                    setState(() {
                                      _minRatingFilter = null;
                                    });
                                  },
                                ),
                                if (_selectedDifficultyFilter != null) const SizedBox(width: 8),
                              ],
                              if (_selectedDifficultyFilter != null) ...[
                                _buildActiveFilterChip(
                                  label: 'Kesulitan: $_selectedDifficultyFilter',
                                  onRemove: () {
                                    setState(() {
                                      _selectedDifficultyFilter = null;
                                    });
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Featured Hidden Gems
            if (!isSearchOrFilterActive) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  translate(lang, 'featured_gems'),
                  style: GoogleFonts.lexend(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              height: 320,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                itemCount: filteredPlaces.length,
                itemBuilder: (context, index) {
                  final place = filteredPlaces[index];
                  return FeaturedPlaceCard(
                    place: place,
                    lang: lang,
                    isFavorite: _favoritePlaces.contains(place.name),
                    onFavoriteToggle: _handleFavoriteClick,
                  );
                },
              ),
            ),
            const SizedBox(height: 32),

            // Nearby Expeditions
            if (!isSearchOrFilterActive) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  translate(lang, 'nearby_expeditions'),
                  style: GoogleFonts.lexend(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              itemCount: filteredPlaces.length,
              itemBuilder: (context, index) {
                final place = filteredPlaces[index];
                return NearbyPlaceCard(
                  place: place,
                  lang: lang,
                  isFavorite: _favoritePlaces.contains(place.name),
                  onFavoriteToggle: _handleFavoriteClick,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortDropdown(String lang) {
    bool isSortActive = _sortBy != 'none';
    
    return GestureDetector(
      onTap: () {
        showSortBottomSheet(
          context: context,
          lang: lang,
          initialSortBy: _sortBy,
          onApply: (sortBy) {
            setState(() {
              _sortBy = sortBy;
            });
          },
        );
      },
      child: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: isSortActive ? const Color(0xFFea580c) : const Color(0xFF322915),
          border: Border.all(color: const Color(0xFF45483f)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(
          Icons.sort, 
          color: const Color(0xFFf1e1c3), 
          size: 20
        ),
      ),
    );
  }

  Widget _buildActiveFilterChip({required String label, required VoidCallback onRemove}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFea580c).withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFea580c), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.lexend(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFea580c),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close,
              size: 16,
              color: Color(0xFFea580c),
            ),
          ),
        ],
      ),
    );
  }
}
