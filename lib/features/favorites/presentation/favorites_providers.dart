import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/favorites_repository_impl.dart';
import '../data/firestore_data_source.dart';
import '../domain/favorite_model.dart';
import '../domain/favorites_repository.dart';

final firestoreDataSourceProvider = Provider<FirestoreDataSource>(
  (_) => FirestoreDataSource(),
);

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepositoryImpl(ref.watch(firestoreDataSourceProvider)),
);

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<FavoriteModel>>(
  FavoritesNotifier.new,
);

class FavoritesNotifier extends AsyncNotifier<List<FavoriteModel>> {
  @override
  Future<List<FavoriteModel>> build() async {
    final user = ref.watch(authStateProvider).value;
    if (user == null) return [];

    final stream = ref
        .watch(favoritesRepositoryProvider)
        .watchFavorites(user.uid);

    ref.onDispose(() {});
    return stream.first;
  }

  Stream<List<FavoriteModel>> _stream(User user) =>
      ref.read(favoritesRepositoryProvider).watchFavorites(user.uid);

  void listenStream() {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    _stream(user).listen((list) {
      state = AsyncData(list);
    });
  }

  Future<void> addFavorite({
    required String mealId,
    required String name,
    String? thumbnailUrl,
    String? category,
  }) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final favorite = FavoriteModel(
      id: mealId,
      mealId: mealId,
      name: name,
      thumbnailUrl: thumbnailUrl,
      category: category,
      addedAt: DateTime.now(),
    );
    await ref.read(favoritesRepositoryProvider).addFavorite(user.uid, favorite);
    final current = state.value ?? [];
    if (!current.any((f) => f.mealId == mealId)) {
      state = AsyncData([favorite, ...current]);
    }
  }

  Future<void> removeFavorite(String mealId) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    await ref.read(favoritesRepositoryProvider).removeFavorite(user.uid, mealId);
    final current = state.value ?? [];
    state = AsyncData(current.where((f) => f.mealId != mealId).toList());
  }

  Future<void> refresh() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) {
      state = const AsyncData([]);
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(favoritesRepositoryProvider).watchFavorites(user.uid).first,
    );
  }
}
