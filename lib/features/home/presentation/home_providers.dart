import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/home_repository_impl.dart';
import '../data/meal_api_client.dart';
import '../domain/category_model.dart';
import '../domain/home_repository.dart';
import '../domain/meal_model.dart';

final mealApiClientProvider = Provider<MealApiClient>((_) => MealApiClient());

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepositoryImpl(ref.watch(mealApiClientProvider)),
);

final selectedCategoryProvider = StateProvider<String>((ref) => '');

final searchQueryProvider = StateProvider<String>((ref) => '');

final categoriesProvider = AsyncNotifierProvider<CategoriesNotifier, List<CategoryModel>>(
  CategoriesNotifier.new,
);

class CategoriesNotifier extends AsyncNotifier<List<CategoryModel>> {
  @override
  Future<List<CategoryModel>> build() =>
      ref.watch(homeRepositoryProvider).getCategories();
}

final mealsProvider = AsyncNotifierProvider<MealsNotifier, List<MealModel>>(
  MealsNotifier.new,
);

class MealsNotifier extends AsyncNotifier<List<MealModel>> {
  static const _cacheKey = 'cached_meals';

  @override
  Future<List<MealModel>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null) {
      try {
        final list = jsonDecode(cached) as List;
        return list.map((e) => MealModel.fromJson(e as Map<String, dynamic>)).toList();
      } catch (_) {}
    }
    return _fetchAndCache('');
  }

  Future<List<MealModel>> _fetchAndCache(String query) async {
    final meals = await ref.read(homeRepositoryProvider).searchMeals(
          query.isEmpty ? 'a' : query,
        );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(meals.map((m) => m.toJson()).toList()));
    return meals;
  }

  Future<void> search(String query) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchAndCache(query));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final query = ref.read(searchQueryProvider);
    state = await AsyncValue.guard(() => _fetchAndCache(query));
  }

  Future<void> loadByCategory(String category) async {
    if (category.isEmpty) {
      await refresh();
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(homeRepositoryProvider).getMealsByCategory(category),
    );
  }
}

final filteredMealsProvider = Provider<AsyncValue<List<MealModel>>>((ref) {
  final mealsAsync = ref.watch(mealsProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();
  return mealsAsync.whenData(
    (meals) => query.isEmpty
        ? meals
        : meals.where((m) => m.name.toLowerCase().contains(query)).toList(),
  );
});
