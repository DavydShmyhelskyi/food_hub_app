import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../favorites/presentation/favorites_providers.dart';
import 'home_providers.dart';
import 'widgets/category_chip.dart';
import 'widgets/meal_card.dart';
import 'widgets/shimmer_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    ref.read(searchQueryProvider.notifier).state = value;
    if (value.length >= 2 || value.isEmpty) {
      ref.read(mealsProvider.notifier).search(value.isEmpty ? 'a' : value);
    }
  }

  void _selectCategory(String category) {
    ref.read(selectedCategoryProvider.notifier).state = category;
    ref.read(mealsProvider.notifier).loadByCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final mealsAsync = ref.watch(filteredMealsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final favorites = ref.watch(favoritesProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final hPad = _horizontalPadding(screenWidth);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: l.randomMeal,
            onPressed: _loadRandom,
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () => context.push(AppRoutes.favorites),
          ),
          IconButton(
            icon: const Icon(Icons.person_outlined),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(mealsProvider.notifier).refresh(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 8),
                    child: SearchBar(
                      controller: _searchCtrl,
                      hintText: l.searchHint,
                      leading: const Icon(Icons.search),
                      trailing: [
                        if (_searchCtrl.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _onSearchChanged('');
                            },
                          ),
                      ],
                      onChanged: _onSearchChanged,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: categoriesAsync.when(
                    loading: () => const SizedBox(height: 48),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (categories) => SizedBox(
                      height: 52,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        children: [
                          CategoryChip(
                            label: l.allCategories,
                            selected: selectedCategory.isEmpty,
                            onTap: () => _selectCategory(''),
                          ),
                          ...categories.map(
                            (c) => CategoryChip(
                              label: c.name,
                              selected: selectedCategory == c.name,
                              onTap: () => _selectCategory(c.name),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                mealsAsync.when(
                  loading: () => SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    sliver: SliverGrid.count(
                      crossAxisCount: _crossAxisCount(screenWidth),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.82,
                      children: List.generate(6, (_) => const ShimmerCard()),
                    ),
                  ),
                  error: (e, _) => SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline,
                              size: 48, color: Theme.of(context).colorScheme.error),
                          const SizedBox(height: 16),
                          Text(l.error),
                          const SizedBox(height: 8),
                          FilledButton.tonal(
                            onPressed: () => ref.read(mealsProvider.notifier).refresh(),
                            child: Text(l.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                  data: (meals) => meals.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.search_off, size: 64),
                                const SizedBox(height: 12),
                                Text(l.noResults),
                              ],
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 16),
                          sliver: SliverGrid.count(
                            crossAxisCount: _crossAxisCount(screenWidth),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.82,
                            children: meals
                                .map((m) {
                                  final isFav = favorites.value
                                          ?.any((f) => f.mealId == m.id) ??
                                      false;
                                  return MealCard(
                                    meal: m,
                                    isFavorite: isFav,
                                    onFavoriteToggled: () {
                                      if (isFav) {
                                        ref
                                            .read(favoritesProvider.notifier)
                                            .removeFavorite(m.id);
                                      } else {
                                        ref
                                            .read(favoritesProvider.notifier)
                                            .addFavorite(
                                              mealId: m.id,
                                              name: m.name,
                                              thumbnailUrl: m.thumbnailUrl,
                                              category: m.category,
                                            );
                                      }
                                    },
                                    onTap: () => context.push(
                                      '${AppRoutes.details}/${m.id}',
                                    ),
                                  );
                                })
                                .toList(),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loadRandom() async {
    final meal = await ref.read(homeRepositoryProvider).getRandomMeal();
    if (meal != null && mounted) {
      context.push('${AppRoutes.details}/${meal.id}');
    }
  }

  int _crossAxisCount(double width) {
    if (width >= 1200) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  double _horizontalPadding(double width) {
    if (width >= 1200) return 48;
    if (width >= 600) return 24;
    return 16;
  }
}
