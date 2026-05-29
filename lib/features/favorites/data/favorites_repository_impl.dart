import '../domain/favorite_model.dart';
import '../domain/favorites_repository.dart';
import 'firestore_data_source.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FirestoreDataSource _dataSource;

  FavoritesRepositoryImpl(this._dataSource);

  @override
  Stream<List<FavoriteModel>> watchFavorites(String uid) =>
      _dataSource.watchFavorites(uid);

  @override
  Future<void> addFavorite(String uid, FavoriteModel favorite) =>
      _dataSource.addFavorite(uid, favorite);

  @override
  Future<void> removeFavorite(String uid, String mealId) =>
      _dataSource.removeFavorite(uid, mealId);
}
