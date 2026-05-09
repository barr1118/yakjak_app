class Place {
  final String name;
  final String image;
  final String description;
  final double lat;
  final double lng;
  final List<List<double>> track;
  final String difficulty;
  final String category;
  final double distance;
  final String estTime;
  final int elevationGain;
  final double rating;

  Place({
    required this.name,
    required this.image,
    required this.description,
    required this.lat,
    required this.lng,
    required this.track,
    required this.difficulty,
    required this.category,
    required this.distance,
    required this.estTime,
    required this.elevationGain,
    required this.rating,
  });
}
