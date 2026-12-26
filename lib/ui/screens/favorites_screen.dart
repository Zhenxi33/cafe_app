import 'package:flutter/material.dart';

import '../../data/mock_drinks.dart';
import '../../model/drink.dart';
import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_card.dart';
import '../widgets/drink_image_frame.dart';
import '../widgets/empty_state_card.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.state});

  final CafeAppState state;

  Future<void> _quickAddToCart(BuildContext context, Drink drink) async {
    final isBakery = drink.category == 'BAKERY';
    try {
      await state.addToCart(
        drink: drink,
        size: isBakery ? 'STD' : 'M',
        sugarLevel: isBakery ? 'Standard' : '50%',
        iceLevel: isBakery ? 'N/A' : 'Normal',
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${drink.name} added to cart')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not add item to cart. Please try again.'),
          ),
        );
    }
  }

  Future<void> _toggleFavorite(BuildContext context, String drinkId) async {
    try {
      await state.toggleFavorite(drinkId);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not update favorites. Please try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final favoriteIds = state.favoriteDrinkIds;
          final favoriteDrinks = MockDrinks.items
              .where((drink) => favoriteIds.contains(drink.id))
              .toList();

          if (favoriteDrinks.isEmpty) {
            return EmptyStateCard(
              icon: Icons.favorite_border_rounded,
              title: 'No favorites yet',
              message: 'Tap the heart icon on any drink or pastry to save it here for quick reordering.',
              actionLabel: 'Explore Menu',
              onAction: () => Navigator.of(context).pop(),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favoriteDrinks.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final drink = favoriteDrinks[index];
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ProductDetailScreen(state: state, drink: drink),
                    ),
                  );
                },
                child: BrutalistCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DrinkImageFrame(
                        assetPath: drink.assetPath,
                        width: 84,
                        height: 84,
                        radius: 12,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    drink.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () =>
                                      _toggleFavorite(context, drink.id),
                                  child: const Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: Icon(
                                      Icons.favorite_rounded,
                                      color: BrutalistColors.danger,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            BrutalistBadge.forTag(
                              drink.badge ?? drink.category,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  BrutalistFormatters.price(drink.price),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                GestureDetector(
                                  onTap: () => _quickAddToCart(context, drink),
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                      color: BrutalistColors.caramel,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.add_rounded,
                                      size: 18,
                                      color: BrutalistColors.surface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
