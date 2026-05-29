import 'favorite_model.dart';

abstract class FavoritesRepository {
  Stream<List<FavoriteModel>> watchFavorites(String uid);
  Future<void> addFavorite(String uid, FavoriteModel favorite);
  Future<void> removeFavorite(String uid, String mealId);
}
