import 'package:flutter/material.dart';

import '../../data/mock_drinks.dart';
import '../../model/drink.dart';
import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/drink_image_frame.dart';
import '../widgets/empty_state_card.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.state});

  final CafeAppState state;

  Future<void> _quickAddToCart(BuildContext context, Drink drink) async {
    final isBakery = drink.category == 'BAKERY';
    await state.addToCart(
      drink: drink,
      size: isBakery ? 'STD' : 'M',
      sugarLevel: isBakery ? 'Standard' : '50%',
      iceLevel: isBakery ? 'N/A' : 'Normal',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${drink.name.toUpperCase()} ADDED TO CART')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SAVED DRINKS')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final favoriteIds = state.favoriteDrinkIds;
          final favoriteDrinks = MockDrinks.items
              .where((drink) => favoriteIds.contains(drink.id))
              .toList();

          if (favoriteDrinks.isEmpty) {
            return EmptyStateCard(
              icon: Icons.favorite_border_sharp,
              title: '[ NO SAVED ITEMS ]',
              message: 'Tap the heart on any menu item to bookmark it here.',
              actionLabel: '[ EXPLORE MENU ]',
              onAction: () => Navigator.of(context).pop(),
            );
          }

          return ListView.builder(
            itemCount: favoriteDrinks.length,
            itemBuilder: (context, index) {
              final drink = favoriteDrinks[index];
              return InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ProductDetailScreen(state: state, drink: drink),
                    ),
                  );
                },
                child: Container(
                  decoration: const BoxDecoration(
                    color: BrutalistColors.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: BrutalistColors.black,
                        width: BrutalistTheme.borderWidth,
                      ),
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DrinkImageFrame(
                          imageUrl: drink.imageUrl,
                          assetPath: drink.assetPath,
                          width: 96,
                          height: 102,
                        ),
                        const VerticalDivider(),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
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
                                          state.toggleFavorite(drink.id),
                                      child: const Padding(
                                        padding: EdgeInsets.only(left: 8),
                                        child: Icon(
                                          Icons.favorite_sharp,
                                          color: BrutalistColors.red,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                BrutalistBadge(label: drink.category),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      BrutalistFormatters.price(drink.price),
                                      style: const TextStyle(
                                        fontFamily: BrutalistTheme.monoFont,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14,
                                      ),
                                    ),
                                    BrutalistButton(
                                      label: '[ + ADD ]',
                                      fullWidth: false,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      onPressed: () =>
                                          _quickAddToCart(context, drink),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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
