import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../favorites/presentation/favorites_providers.dart';
import '../domain/meal_details_model.dart';
import 'details_providers.dart';

class DetailsScreen extends ConsumerWidget {
  final String mealId;

  const DetailsScreen({super.key, required this.mealId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final detailsAsync = ref.watch(mealDetailsProvider(mealId));
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.value?.any((f) => f.mealId == mealId) ?? false;

    return Scaffold(
      body: detailsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              Text(l.error),
            ],
          ),
        ),
        data: (meal) {
          if (meal == null) return Center(child: Text(l.noData));

          return LayoutBuilder(
            builder: (context, constraints) {
              // Two-column layout on wide screens
              if (constraints.maxWidth >= 800) {
                return _WideLayout(
                  meal: meal,
                  isFavorite: isFavorite,
                  mealId: mealId,
                  ref: ref,
                  l: l,
                );
              }
              return _NarrowLayout(
                meal: meal,
                isFavorite: isFavorite,
                mealId: mealId,
                ref: ref,
                l: l,
              );
            },
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Wide (>= 800 px): image left | scrollable details right
// ─────────────────────────────────────────────────────────────────────────────
class _WideLayout extends StatelessWidget {
  final MealDetailsModel meal;
  final bool isFavorite;
  final String mealId;
  final WidgetRef ref;
  final AppLocalizations l;

  const _WideLayout({
    required this.meal,
    required this.isFavorite,
    required this.mealId,
    required this.ref,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Left: sticky image pane ────────────────────────────────────
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.40,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'meal-${meal.id}',
                child: meal.thumbnailUrl != null
                    ? Image.network(
                        meal.thumbnailUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.grey),
                      )
                    : const ColoredBox(color: Colors.grey),
              ),
              // Top bar: back + favorite
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 8,
                right: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _GlassButton(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    _GlassButton(
                      icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                      iconColor: isFavorite ? Colors.redAccent : Colors.white,
                      onTap: () => _toggleFavorite(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Right: scrollable details ──────────────────────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 40),
            child: _DetailsContent(meal: meal, l: l),
          ),
        ),
      ],
    );
  }

  void _toggleFavorite(BuildContext context) {
    if (isFavorite) {
      ref.read(favoritesProvider.notifier).removeFavorite(mealId);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.removedFromFavorites)));
    } else {
      ref.read(favoritesProvider.notifier).addFavorite(
            mealId: mealId,
            name: meal.name,
            thumbnailUrl: meal.thumbnailUrl,
            category: meal.category,
          );
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.addedToFavorites)));
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Narrow (< 800 px): SliverAppBar design
// ─────────────────────────────────────────────────────────────────────────────
class _NarrowLayout extends StatelessWidget {
  final MealDetailsModel meal;
  final bool isFavorite;
  final String mealId;
  final WidgetRef ref;
  final AppLocalizations l;

  const _NarrowLayout({
    required this.meal,
    required this.isFavorite,
    required this.mealId,
    required this.ref,
    required this.l,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          actions: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: IconButton(
                key: ValueKey(isFavorite),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.redAccent : null,
                ),
                onPressed: () {
                  if (isFavorite) {
                    ref.read(favoritesProvider.notifier).removeFavorite(mealId);
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.removedFromFavorites)));
                  } else {
                    ref.read(favoritesProvider.notifier).addFavorite(
                          mealId: mealId,
                          name: meal.name,
                          thumbnailUrl: meal.thumbnailUrl,
                          category: meal.category,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.addedToFavorites)));
                  }
                },
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              meal.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
              ),
            ),
            background: Hero(
              tag: 'meal-${meal.id}',
              child: meal.thumbnailUrl != null
                  ? Image.network(
                      meal.thumbnailUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.grey),
                    )
                  : const ColoredBox(color: Colors.grey),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            child: _DetailsContent(meal: meal, l: l),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared content widget (used by both layouts)
// ─────────────────────────────────────────────────────────────────────────────
class _DetailsContent extends StatelessWidget {
  final MealDetailsModel meal;
  final AppLocalizations l;

  const _DetailsContent({required this.meal, required this.l});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category + area chips
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (meal.category.isNotEmpty)
              Chip(
                avatar: const Icon(Icons.category_outlined, size: 16),
                label: Text(meal.category),
              ),
            if (meal.area.isNotEmpty)
              Chip(
                avatar: const Icon(Icons.place_outlined, size: 16),
                label: Text(meal.area),
              ),
          ],
        ),
        const SizedBox(height: 24),

        // Ingredients section
        _SectionHeader(title: l.ingredients),
        const SizedBox(height: 12),
        ...List.generate(
          meal.ingredients.length,
          (i) => _IngredientChip(
            ingredient: meal.ingredients[i],
            measure: meal.measures.length > i ? meal.measures[i] : '',
          ),
        ),
        const SizedBox(height: 24),

        // Instructions section
        _SectionHeader(title: l.instructions),
        const SizedBox(height: 12),
        Text(
          meal.instructions ?? '',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      );
}

/// Styled ingredient chip: name on left, measure badge on right.
class _IngredientChip extends StatelessWidget {
  final String ingredient;
  final String measure;

  const _IngredientChip({required this.ingredient, required this.measure});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: cs.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: cs.secondaryContainer,
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.restaurant_outlined, size: 16, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              ingredient,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          if (measure.isNotEmpty) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                measure,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Semi-transparent circular button for the wide layout header.
class _GlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _GlassButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.50),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
      );
}
