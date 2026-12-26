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
  String _paymentMethod = 'ABA Pay';
  bool _isPlacingOrder = false;

  static const List<String> _paymentMethods = ['ABA Pay', 'Cash', 'Card'];

  Future<void> _placeOrder() async {
    if (widget.state.isCartEmpty || _isPlacingOrder) return;

    setState(() => _isPlacingOrder = true);

    try {
      final order = await widget.state.placeOrder(
        paymentMethod: _paymentMethod,
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderConfirmationScreen(
            state: widget.state,
            order: order,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPlacingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('COULD NOT SAVE ORDER. PLEASE TRY AGAIN.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.state.cartSubtotal;

    return Scaffold(
      appBar: AppBar(title: const Text('CHECKOUT SUMMARY')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionBand(title: '01 // STORE PICKUP', topBorder: false),
            const Padding(
              padding: EdgeInsets.all(14),
              child: BrutalistCard(
                color: BrutalistColors.concrete,
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CAFE BLISS PICKUP COUNTER',
                      style: TextStyle(
                        fontFamily: BrutalistTheme.monoFont,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Estimated wait: 5–10 min. Show your order number at the counter when READY.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SectionBand(title: '02 // PAYMENT METHOD'),
            Column(
              children: _paymentMethods.map((method) {
                final selected = _paymentMethod == method;
                final String detail;
                switch (method) {
                  case 'ABA Pay':
                    detail = 'KHQR INSTANT SCAN';
                  case 'Card':
                    detail = 'VISA / MASTERCARD';
                  default:
                    detail = 'PAY AT COUNTER';
                }
                return InkWell(
                  onTap: () => setState(() => _paymentMethod = method),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? BrutalistColors.black
                          : BrutalistColors.surface,
                      border: const Border(
                        bottom: BorderSide(
                          color: BrutalistColors.black,
                          width: BrutalistTheme.borderWidth,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          selected ? '[X]' : '[ ]',
                          style: TextStyle(
                            fontFamily: BrutalistTheme.monoFont,
                            fontWeight: FontWeight.w900,
                            color: selected
                                ? BrutalistColors.background
                                : BrutalistColors.black,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                method.toUpperCase(),
                                style: TextStyle(
                                  fontFamily: BrutalistTheme.monoFont,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: selected
                                      ? BrutalistColors.background
                                      : BrutalistColors.black,
                                ),
                              ),
                              Text(
                                detail,
                                style: TextStyle(
                                  fontFamily: BrutalistTheme.monoFont,
                                  fontSize: 10.5,
                                  color: selected
                                      ? BrutalistColors.concrete
                                      : BrutalistColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SectionBand(title: '03 // ORDER SUMMARY'),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  ...widget.state.cartItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '[${item.quantity}x]',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.drink.name,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                Text(
                                  item.customizationSummary,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            BrutalistFormatters.price(item.totalPrice),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TOTAL',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        BrutalistFormatters.price(total),
                        style: Theme.of(context).textTheme.headlineSmall,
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
          child: BrutalistButton(
            label: '[ PLACE ORDER • ${BrutalistFormatters.price(total)} ]',
            onPressed: _isPlacingOrder ? null : _placeOrder,
          ),
        ),
      ),
    );
  }
}
