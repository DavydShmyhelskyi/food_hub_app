import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../domain/favorite_model.dart';
import 'favorites_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.myFavorites)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(favoritesProvider.notifier).refresh(),
        child: favoritesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l.error)),
          data: (favorites) {
            if (favorites.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 80,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l.noFavorites,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              );
            }

            final width = MediaQuery.of(context).size.width;
            // Grid on tablet/desktop, list on mobile
            if (width >= 600) {
              return _FavoritesGrid(
                favorites: favorites,
                onDelete: (mealId) => _confirmDelete(context, ref, mealId, l),
                onTap: (mealId) => context.push('${AppRoutes.details}/$mealId'),
              );
            }
            return _FavoritesList(
              favorites: favorites,
              onDelete: (mealId) => _confirmDelete(context, ref, mealId, l),
              onTap: (mealId) => context.push('${AppRoutes.details}/$mealId'),
            );
          },
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String mealId,
    AppLocalizations l,
  ) {
    showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.delete),
        content: Text(l.removeFromFavorites),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              ref.read(favoritesProvider.notifier).removeFavorite(mealId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l.removedFromFavorites)),
              );
            },
            child: Text(l.delete),
          ),
        ],
      ),
    );
  }
}

// ─── Mobile list ─────────────────────────────────────────────────────────────

class _FavoritesList extends StatelessWidget {
  final List<FavoriteModel> favorites;
  final void Function(String mealId) onDelete;
  final void Function(String mealId) onTap;

  const _FavoritesList({
    required this.favorites,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final fav = favorites[index];
        return _FavoriteListTile(fav: fav, onDelete: onDelete, onTap: onTap);
      },
    );
  }
}

// ─── Tablet/Desktop grid ─────────────────────────────────────────────────────

class _FavoritesGrid extends StatelessWidget {
  final List<FavoriteModel> favorites;
  final void Function(String mealId) onDelete;
  final void Function(String mealId) onTap;

  const _FavoritesGrid({
    required this.favorites,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1200 ? 4 : 3;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1400),
        child: GridView.builder(
          padding: EdgeInsets.symmetric(
            horizontal: width >= 1200 ? 48 : 24,
            vertical: 16,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final fav = favorites[index];
            return _FavoriteGridCard(fav: fav, onDelete: onDelete, onTap: onTap);
          },
        ),
      ),
    );
  }
}

// ─── Shared item widgets ──────────────────────────────────────────────────────

class _FavoriteListTile extends StatelessWidget {
  final FavoriteModel fav;
  final void Function(String) onDelete;
  final void Function(String) onTap;

  const _FavoriteListTile({
    required this.fav,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: fav.thumbnailUrl != null
            ? Hero(
                tag: 'fav-${fav.mealId}',
                child: SizedBox(
                  width: 80,
                  child: Image.network(
                    fav.thumbnailUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.restaurant),
                  ),
                ),
              )
            : const SizedBox(
                width: 80,
                child: Center(child: Icon(Icons.restaurant, size: 32)),
              ),
        title: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Text(
            fav.name,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        subtitle: fav.category != null
            ? Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Text(fav.category!),
              )
            : null,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () => onDelete(fav.mealId),
        ),
        onTap: () => onTap(fav.mealId),
      ),
    );
  }
}

class _FavoriteGridCard extends StatelessWidget {
  final FavoriteModel fav;
  final void Function(String) onDelete;
  final void Function(String) onTap;

  const _FavoriteGridCard({
    required this.fav,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onTap(fav.mealId),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'fav-${fav.mealId}',
                    child: fav.thumbnailUrl != null
                        ? Image.network(fav.thumbnailUrl!, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholder(cs))
                        : _placeholder(cs),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 24, 36, 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.72),
                          ],
                        ),
                      ),
                      child: Text(
                        fav.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => onDelete(fav.mealId),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.50),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.delete_outline,
                            color: Colors.redAccent, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (fav.category != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                child: Chip(
                  label: Text(fav.category!),
                  labelStyle: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: cs.onSecondaryContainer),
                  backgroundColor: cs.secondaryContainer,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(ColorScheme cs) => Container(
        color: cs.surfaceContainerHighest,
        child: Center(child: Icon(Icons.restaurant, color: cs.onSurfaceVariant, size: 40)),
      );
}
