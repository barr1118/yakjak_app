import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/globals.dart';
import '../models/place.dart';
import '../utils/translations.dart';
import '../widgets/login_dialog.dart';

class DetailPage extends StatefulWidget {
  final Place place;

  const DetailPage({Key? key, required this.place}) : super(key: key);

  @override
  _DetailPageState createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isFavorite = false;
  StreamSubscription? _userSub;
  StreamSubscription? _favSub;

  @override
  void initState() {
    super.initState();
    _userSub = authService.userStream.listen((user) {
      _favSub?.cancel();
      if (user != null) {
        _favSub = firestoreService.getUserFavoritesStream(user.uid).listen((
          favorites,
        ) {
          if (mounted) {
            setState(() {
              _isFavorite = favorites.contains(widget.place.name);
            });
          }
        });
      } else {
        if (mounted) {
          setState(() {
            _isFavorite = false;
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

  void _handleFavoriteClick() async {
    final user = authService.currentUser;
    if (user == null) {
      final success = await showDialog<bool>(
        context: context,
        builder: (context) => LoginDialog(authService: authService),
      );
      if (success != true) return;
    }

    final currentUser = authService.currentUser;
    if (currentUser != null) {
      await firestoreService.toggleFavorite(
        currentUser.uid,
        widget.place.name,
        _isFavorite,
      );
    }
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF271e0c),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14, color: const Color(0xFF8f9287)),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: const Color(0xFF8f9287),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFf1e1c3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = appLanguage.value;
    List<LatLng> polylinePoints = widget.place.track.map<LatLng>((point) {
      return LatLng(point[0], point[1]);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF140d01),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: const BoxDecoration(
          color: Color(0xFF1c1203),
          border: Border(top: BorderSide(color: Color(0xFF45483f))),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "⭐ ${widget.place.rating}",
                    style: GoogleFonts.lexend(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFf1e1c3),
                    ),
                  ),
                  Text(
                    translate(lang, 'rating') ?? "Rating",
                    style: GoogleFonts.lexend(
                      fontSize: 12,
                      color: const Color(0xFF8f9287),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 32),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to expedition
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFea580c),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    translate(lang, 'Start Expedition') ?? "Start Expedition",
                    style: GoogleFonts.lexend(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 450.0,
            pinned: true,
            backgroundColor: const Color(0xFF140d01),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.4),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFFf1e1c3)),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black.withOpacity(0.4),
                  child: IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite
                          ? const Color(0xFFea580c)
                          : const Color(0xFFf1e1c3),
                    ),
                    onPressed: _handleFavoriteClick,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(widget.place.image, fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          const Color(0xFF140d01),
                          const Color(0xFF140d01).withOpacity(0.8),
                          Colors.transparent,
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 24,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: widget.place.difficulty == "Hard"
                                ? const Color(0xFF93000a)
                                : const Color(0xFF424a30),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            translate(
                              lang,
                              widget.place.difficulty,
                            ).toUpperCase(),
                            style: GoogleFonts.lexend(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: widget.place.difficulty == "Hard"
                                  ? const Color(0xFFffdad6)
                                  : const Color(0xFFb0b999),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.place.name,
                          style: GoogleFonts.lexend(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFFf1e1c3),
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Color(0xFFea580c),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "${widget.place.lat}, ${widget.place.lng}",
                              style: GoogleFonts.lexend(
                                fontSize: 14,
                                color: const Color(0xFFbbcca3),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                // Bento Grid Stats
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    children: [
                      _buildStatItem(
                        Icons.map,
                        translate(lang, 'stat_distance'),
                        "${widget.place.distance} ${translate(lang, 'unit_km')}",
                      ),
                      const SizedBox(width: 16),
                      _buildStatItem(
                        Icons.timer,
                        translate(lang, 'stat_time'),
                        widget.place.estTime
                            .replaceAll("hrs", translate(lang, 'unit_hrs'))
                            .replaceAll("min", translate(lang, 'unit_min')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    children: [
                      _buildStatItem(
                        Icons.trending_up,
                        translate(lang, 'stat_elevation'),
                        "${widget.place.elevationGain} ${translate(lang, 'unit_m')}",
                      ),
                      const SizedBox(width: 16),
                      _buildStatItem(
                        Icons.category,
                        translate(lang, 'stat_type'),
                        translate(lang, widget.place.category),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Description Box
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    translate(lang, 'trail_overview'),
                    style: GoogleFonts.lexend(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFf1e1c3),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    translate(lang, widget.place.description),
                    style: GoogleFonts.lexend(
                      fontSize: 16,
                      color: const Color(0xFF8f9287),
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Map Preview
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    translate(lang, 'preview_trek'),
                    style: GoogleFonts.lexend(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFf1e1c3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    height: 250,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF45483f),
                        width: 1.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: LatLng(
                            widget.place.lat,
                            widget.place.lng,
                          ),
                          initialZoom: 13.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                            userAgentPackageName: 'com.example.yakjak_app',
                          ),
                          if (widget.place.track.isNotEmpty)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: polylinePoints,
                                  strokeWidth: 4.0,
                                  color: const Color(0xFFbbcca3),
                                ),
                              ],
                            ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(
                                  widget.place.lat,
                                  widget.place.lng,
                                ),
                                width: 80,
                                height: 80,
                                child: const Icon(
                                  Icons.location_on,
                                  color: Color(0xFFea580c),
                                  size: 40,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 48), // Padding before end of scroll
              ],
            ),
          ),
        ],
      ),
    );
  }
}
