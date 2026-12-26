import 'package:flutter/material.dart';

import '../../model/cart_item.dart';
import '../../state/cafe_app_state.dart';
import '../theme/cafe_theme.dart';
import '../widgets/cafe_button.dart';
import '../widgets/cafe_card.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/drink_image_frame.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/quantity_stepper.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.state});

  final CafeAppState state;

  Future<void> _runCartAction(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not update your cart. Please try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        actions: [
          ListenableBuilder(
            listenable: state,
            builder: (context, _) {
              if (state.isCartEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () async {
                  final confirmed = await showConfirmDialog(
                    context: context,
                    title: 'Clear Cart',
                    message: 'Remove all items from your shopping cart?',
                    confirmLabel: 'Clear',
                    isDanger: true,
                  );
                  if (confirmed && context.mounted) {
                    await _runCartAction(context, state.clearCart);
                  }
                },
                child: const Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: CafeColors.danger,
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
            return EmptyStateCard(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Explore our espresso, cold brew, matcha, and bakery items to start an order.',
              actionLabel: 'Browse Menu',
              onAction: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.cartItems.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _CartItemCard(
                      state: state,
                      item: state.cartItems[index],
                      onAction: (action) => _runCartAction(context, action),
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

  Widget _buildSummaryFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: CafeColors.surface,
        border: Border(
          top: BorderSide(
            color: CafeColors.hairline,
            width: CafeTheme.borderWidth,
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
                    'Subtotal (${state.cartItemCount} items)',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontSize: 14),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  CafeFormatters.price(state.cartSubtotal),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 14),
            CafeButton(
              label: 'Proceed to Checkout',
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

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.state,
    required this.item,
    required this.onAction,
  });

  final CafeAppState state;
  final CartItem item;
  final Future<void> Function(Future<void> Function() action) onAction;

  Future<void> _confirmRemove(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Remove Item',
      message: 'Remove ${item.drink.name} from your shopping cart?',
      confirmLabel: 'Remove',
      isDanger: true,
    );
    if (confirmed && context.mounted) {
      await onAction(() => state.removeCartItem(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CafeCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DrinkImageFrame(
            assetPath: item.drink.assetPath,
            width: 82,
            height: 82,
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
                        item.drink.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _confirmRemove(context),
                      child: const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: CafeColors.taupe,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.customizationSummary,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      CafeFormatters.price(item.totalPrice),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    QuantityStepper(
                      quantity: item.quantity,
                      compact: true,
                      onDecrement: () {
                        if (item.quantity <= 1) {
                          _confirmRemove(context);
                        } else {
                          onAction(() => state.decrementCartItem(item.id));
                        }
                      },
                      onIncrement: () =>
                          onAction(() => state.incrementCartItem(item.id)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
