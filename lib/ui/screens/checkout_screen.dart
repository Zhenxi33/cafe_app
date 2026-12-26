import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/brutalist_card.dart';
import '../widgets/section_band.dart';
import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.state});

  final CafeAppState state;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const String _paymentMethod = 'Cash';
  bool _isPlacingOrder = false;

  Future<void> _placeOrder() async {
    if (widget.state.isCartEmpty || _isPlacingOrder) return;

    setState(() => _isPlacingOrder = true);

    try {
      final order = await widget.state.placeOrder(
        paymentMethod: _paymentMethod,
      );

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) =>
              OrderConfirmationScreen(state: widget.state, order: order),
        ),
        (route) => route.isFirst,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPlacingOrder = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save your order. Please try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isPlacingOrder,
      child: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final items = widget.state.cartItems;
          final total = widget.state.cartSubtotal;
          final canPlaceOrder = !_isPlacingOrder && items.isNotEmpty;

          return Scaffold(
            appBar: AppBar(title: const Text('Checkout Summary')),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionBand(title: 'Store Pickup'),
                  BrutalistCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: BrutalistColors.softSurface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.storefront_outlined,
                            size: 20,
                            color: BrutalistColors.caramel,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cafe Bliss Pickup Counter',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Ready in ~6 minutes • Show your order number at the counter',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionBand(title: 'Payment Method'),
                  BrutalistCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.payments_outlined,
                          size: 22,
                          color: BrutalistColors.caramel,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cash',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                'Pay at pickup counter',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.check_circle_rounded,
                          color: BrutalistColors.caramel,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionBand(title: 'Order Summary'),
                  BrutalistCard(
                    child: items.isEmpty
                        ? Text(
                            'Your cart is currently empty.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                        : Column(
                            children: [
                              ...items.map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.quantity} ×',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              color: BrutalistColors.caramel,
                                            ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.drink.name,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge,
                                            ),
                                            Text(
                                              item.customizationSummary,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '(${BrutalistFormatters.price(item.totalPrice)})',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const Divider(height: 22),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  Text(
                                    BrutalistFormatters.price(total),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: BrutalistColors.surface,
                border: Border(
                  top: BorderSide(
                    color: BrutalistColors.hairline,
                    width: BrutalistTheme.borderWidth,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: BrutalistButton(
                  label: _isPlacingOrder
                      ? 'Placing Order...'
                      : 'Place Order • ${BrutalistFormatters.price(total)}',
                  onPressed: canPlaceOrder ? _placeOrder : null,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
