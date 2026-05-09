import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream to listen to user's favorite places
  Stream<Set<String>> getUserFavoritesStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.id).toSet();
    });
  }

  // Toggle favorite status
  Future<void> toggleFavorite(String userId, String placeName, bool isCurrentlyFavorite) async {
    final docRef = _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(placeName);

    if (isCurrentlyFavorite) {
      // Remove from favorites
      await docRef.delete();
    } else {
      // Add to favorites
      await docRef.set({
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
