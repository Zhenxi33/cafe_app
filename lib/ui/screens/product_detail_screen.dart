import 'package:flutter/material.dart';

import '../../model/cart_item.dart';
import '../../model/drink.dart';
import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/brutalist_card.dart';
import '../widgets/drink_image_frame.dart';
import '../widgets/quantity_stepper.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.state,
    required this.drink,
  });

  final CafeAppState state;
  final Drink drink;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const List<String> _sizes = ['S', 'M', 'L'];
  static const List<String> _sugarLevels = ['0%', '25%', '50%', '75%', '100%'];
  static const List<String> _iceLevels = [
    'No Ice',
    'Less Ice',
    'Normal',
    'Extra Ice',
  ];

  String _selectedSize = 'M';
  String _selectedSugar = '50%';
  String _selectedIce = 'Normal';
  final Set<String> _selectedAddOns = <String>{};
  int _quantity = 1;

  bool get _isBakery => widget.drink.category == 'BAKERY';

  double get _unitPrice {
    final addOnsTotal = _selectedAddOns.fold(
      0.0,
      (sum, name) => sum + DrinkAddOn.priceFor(name),
    );
    return widget.drink.price +
        (_isBakery ? 0.0 : CartItem.sizeExtra(_selectedSize)) +
        addOnsTotal;
  }

  double get _totalPrice => _unitPrice * _quantity;

  Future<void> _addToCart() async {
    await widget.state.addToCart(
      drink: widget.drink,
      size: _isBakery ? 'STD' : _selectedSize,
      sugarLevel: _isBakery ? 'Standard' : _selectedSugar,
      iceLevel: _isBakery ? 'N/A' : _selectedIce,
      addOns: _selectedAddOns.toList(),
      quantity: _quantity,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${widget.drink.name.toUpperCase()} ADDED TO CART'),
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: BrutalistColors.background,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CartScreen(state: widget.state),
                ),
              );
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final drink = widget.drink;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ITEM SPEC'),
        actions: [
          ListenableBuilder(
            listenable: widget.state,
            builder: (context, _) {
              final isFav = widget.state.isFavorite(drink.id);
              return IconButton(
                onPressed: () => widget.state.toggleFavorite(drink.id),
                icon: Icon(
                  isFav ? Icons.favorite_sharp : Icons.favorite_border_sharp,
                  color: isFav ? BrutalistColors.red : BrutalistColors.black,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                DrinkImageFrame(
                  imageUrl: drink.imageUrl,
                  assetPath: drink.assetPath,
                  width: double.infinity,
                  height: 240,
                ),
                if (drink.badge != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: BrutalistBadge.forTag(drink.badge!),
                  ),
              ],
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BrutalistBadge(label: drink.category),
                            const SizedBox(height: 8),
                            Text(
                              drink.name.toUpperCase(),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        BrutalistFormatters.price(drink.price),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    drink.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_isBakery) ...[
                    const _SectionTitle(title: 'CUP SIZE'),
                    const SizedBox(height: 8),
                    Row(
                      children: _sizes.map((size) {
                        final extra = CartItem.sizeExtra(size);
                        final label = extra == 0
                            ? size
                            : '$size +${BrutalistFormatters.price(extra)}';
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: size == _sizes.last ? 0 : 8,
                            ),
                            child: _OptionCell(
                              label: label,
                              selected: _selectedSize == size,
                              onTap: () => setState(() => _selectedSize = size),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const _SectionTitle(title: 'SUGAR LEVEL'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _sugarLevels.map((level) {
                        return _OptionCell(
                          label: level,
                          selected: _selectedSugar == level,
                          onTap: () => setState(() => _selectedSugar = level),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const _SectionTitle(title: 'ICE LEVEL'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _iceLevels.map((level) {
                        return _OptionCell(
                          label: level,
                          selected: _selectedIce == level,
                          onTap: () => setState(() => _selectedIce = level),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const _SectionTitle(title: 'OPTIONAL ADD-ONS'),
                    const SizedBox(height: 8),
                    BrutalistCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Column(
                        children: DrinkAddOn.available.map((addOn) {
                          final checked = _selectedAddOns.contains(addOn.name);
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            value: checked,
                            onChanged: (value) {
                              setState(() {
                                if (value ?? false) {
                                  _selectedAddOns.add(addOn.name);
                                } else {
                                  _selectedAddOns.remove(addOn.name);
                                }
                              });
                            },
                            title: Text(
                              addOn.name,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            secondary: Text(
                              '+${BrutalistFormatters.price(addOn.price)}',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const _SectionTitle(title: 'QUANTITY'),
                  const SizedBox(height: 8),
                  QuantityStepper(
                    quantity: _quantity,
                    onDecrement: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    onIncrement: () => setState(() => _quantity++),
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
            label:
                '[ ADD TO CART • ${BrutalistFormatters.price(_totalPrice)} ]',
            onPressed: _addToCart,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.labelLarge);
  }
}

class _OptionCell extends StatelessWidget {
  const _OptionCell({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? BrutalistColors.black : BrutalistColors.surface,
          border: Border.all(
            color: BrutalistColors.black,
            width: BrutalistTheme.borderWidth,
          ),
        ),
        child: Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: BrutalistTheme.monoFont,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: selected
                ? BrutalistColors.background
                : BrutalistColors.black,
          ),
        ),
      ),
    );
  }
}
