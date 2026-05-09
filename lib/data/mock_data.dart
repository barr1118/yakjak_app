import '../models/place.dart';

final List<Place> mockPlaces = [
  Place(
    name: "Lhok Mata Ie",
    image: "assets/images/Lhok Mata Ie.jpeg",
    description: 'desc_lhok_mata_ie',
    lat: 5.545,
    lng: 95.285,
    track: [
      [5.541, 95.288],
      [5.543, 95.287],
      [5.544, 95.286],
      [5.545, 95.285],
    ],
    difficulty: "Easy",
    category: "Beach",
    distance: 1.38,
    estTime: "0:26 min",
    elevationGain: 132,
    rating: 4.8,
  ),

  Place(
    name: "Goh Leumoe",
    image: "assets/images/goh leumoe.jpg",
    description: 'desc_goh_leumoe',
    lat: 5.532,
    lng: 95.334,
    track: [
      [5.529, 95.332],
      [5.530, 95.333],
      [5.531, 95.333],
      [5.532, 95.334],
    ],
    difficulty: "Hard",
    category: "Mountain",
    distance: 15.6,
    estTime: "8:45 hrs",
    elevationGain: 1250,
    rating: 4.5,
  ),

  Place(
    name: "Lhok Keutapang",
    image: "assets/images/Lhok Keutapang.jpg",
    description: 'desc_lhok_keutapang',
    lat: 5.561,
    lng: 95.317,
    track: [
      [5.558, 95.315],
      [5.559, 95.316],
      [5.560, 95.316],
      [5.561, 95.317],
    ],
    difficulty: "Hard",
    category: "Coastal Trek",
    distance: 12.4,
    estTime: "6:30 hrs",
    elevationGain: 850,
    rating: 4.9,
  ),
];
