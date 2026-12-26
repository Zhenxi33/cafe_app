import 'package:flutter/material.dart';

import '../../model/cart_item.dart';
import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/drink_image_frame.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/quantity_stepper.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.state});

  final CafeAppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SHOPPING CART'),
        actions: [
          ListenableBuilder(
            listenable: state,
            builder: (context, _) {
              if (state.isCartEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () async {
                  final confirmed = await showBrutalistConfirmDialog(
                    context: context,
                    title: 'CLEAR CART',
                    message: 'Remove all items from your shopping cart?',
                    confirmLabel: '[ CLEAR ]',
                    isDanger: true,
                  );
                  if (confirmed) {
                    await state.clearCart();
                  }
                },
                child: const Text(
                  '[ CLEAR ]',
                  style: TextStyle(
                    fontFamily: BrutalistTheme.monoFont,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: BrutalistColors.red,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          if (state.isCartEmpty) {
            return _buildEmptyState(context);
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: state.cartItems.length,
                  itemBuilder: (context, index) {
                    return _CartItemRow(
                      state: state,
                      item: state.cartItems[index],
                    );
                  },
                ),
              ),
              _buildSummaryFooter(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EmptyStateCard(
      icon: Icons.shopping_bag_outlined,
      title: '[ CART IS EMPTY ]',
      message: 'Select drinks or pastries from the menu to begin an order.',
      actionLabel: '[ BROWSE MENU ]',
      onAction: () => Navigator.of(context).pop(),
    );
  }

  Widget _buildSummaryFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: BrutalistColors.concrete,
        border: Border(
          top: BorderSide(
            color: BrutalistColors.black,
            width: BrutalistTheme.borderWidth,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'SUBTOTAL (${state.cartItemCount} ITEMS)',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  BrutalistFormatters.price(state.cartSubtotal),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            BrutalistButton(
              label: '[ PROCEED TO CHECKOUT ]',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CheckoutScreen(state: state),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.state, required this.item});

  final CafeAppState state;
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              imageUrl: item.drink.imageUrl,
              assetPath: item.drink.assetPath,
              width: 96,
              height: 100,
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
                            item.drink.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => state.removeCartItem(item.id),
                          child: const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.close_sharp,
                              size: 18,
                              color: BrutalistColors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.customizationSummary,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontSize: 11.5),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          BrutalistFormatters.price(item.totalPrice),
                          style: const TextStyle(
                            fontFamily: BrutalistTheme.monoFont,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        QuantityStepper(
                          quantity: item.quantity,
                          compact: true,
                          onDecrement: () => state.decrementCartItem(item.id),
                          onIncrement: () => state.incrementCartItem(item.id),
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
    );
  }
}
