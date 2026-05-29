import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/favorite_model.dart';

class FirestoreDataSource {
  final FirebaseFirestore _db;

  FirestoreDataSource({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _favoritesRef(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  Stream<List<FavoriteModel>> watchFavorites(String uid) {
    return _favoritesRef(uid).orderBy('addedAt', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((doc) => FavoriteModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addFavorite(String uid, FavoriteModel favorite) =>
      _favoritesRef(uid).doc(favorite.mealId).set(favorite.toJson());

  Future<void> removeFavorite(String uid, String mealId) =>
      _favoritesRef(uid).doc(mealId).delete();
}
