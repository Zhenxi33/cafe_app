import 'package:flutter/material.dart';

import '../../model/cart_item.dart';
import '../../model/drink.dart';
import '../../service/cart_service.dart';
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
  bool _isAdding = false;

  bool get _isBakery => widget.drink.category == 'BAKERY';

  double get _unitPrice {
    final addOnsTotal = _selectedAddOns.fold(
      0.0,
      (sum, name) => sum + DrinkAddOn.priceFor(name),
    );
    return CartItem.roundCurrency(
      widget.drink.price +
          (_isBakery ? 0.0 : CartItem.sizeExtra(_selectedSize)) +
          addOnsTotal,
    );
  }

  double get _totalPrice => CartItem.roundCurrency(_unitPrice * _quantity);

  Future<void> _addToCart() async {
    if (_isAdding) return;
    setState(() => _isAdding = true);

    try {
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
            content: Text('${widget.drink.name} added to cart'),
            action: SnackBarAction(
              label: 'View Cart',
              textColor: BrutalistColors.caramel,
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
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not add item to cart. Please try again.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  Future<void> _toggleFavorite() async {
    try {
      await widget.state.toggleFavorite(widget.drink.id);
    } catch (_) {
      if (!mounted) return;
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
    final drink = widget.drink;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Drink Details'),
        actions: [
          ListenableBuilder(
            listenable: widget.state,
            builder: (context, _) {
              final isFav = widget.state.isFavorite(drink.id);
              return IconButton(
                onPressed: _toggleFavorite,
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav
                      ? BrutalistColors.danger
                      : BrutalistColors.espresso,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                DrinkImageFrame(
                  assetPath: drink.assetPath,
                  width: double.infinity,
                  height: 250,
                  radius: 16,
                ),
                if (drink.badge != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: BrutalistBadge.forTag(drink.badge!),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BrutalistBadge.forTag(drink.category),
                      const SizedBox(height: 8),
                      Text(
                        drink.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  BrutalistFormatters.price(drink.price),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: BrutalistColors.caramel),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              drink.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 18),
            if (!_isBakery) ...[
              const _SectionTitle(title: 'Cup Size'),
              const SizedBox(height: 10),
              Row(
                children: _sizes.map((size) {
                  final extra = CartItem.sizeExtra(size);
                  final label = extra == 0
                      ? size
                      : '$size (+${BrutalistFormatters.price(extra)})';
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: size == _sizes.last ? 0 : 8,
                      ),
                      child: _OptionPill(
                        label: label,
                        selected: _selectedSize == size,
                        onTap: () => setState(() => _selectedSize = size),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const _SectionTitle(title: 'Sugar Level'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sugarLevels.map((level) {
                  return _OptionPill(
                    label: level,
                    selected: _selectedSugar == level,
                    onTap: () => setState(() => _selectedSugar = level),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const _SectionTitle(title: 'Ice Level'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _iceLevels.map((level) {
                  return _OptionPill(
                    label: level,
                    selected: _selectedIce == level,
                    onTap: () => setState(() => _selectedIce = level),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const _SectionTitle(title: 'Optional Add-Ons'),
              const SizedBox(height: 10),
              BrutalistCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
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
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: BrutalistColors.caramel),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _SectionTitle(title: 'Quantity'),
                QuantityStepper(
                  quantity: _quantity,
                  onDecrement: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                  onIncrement: () {
                    if (_quantity < CartService.maxItemQuantity) {
                      setState(() => _quantity++);
                    }
                  },
                ),
              ],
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
            label: 'Add to Cart • ${BrutalistFormatters.price(_totalPrice)}',
            onPressed: _isAdding ? null : _addToCart,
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
    return Text(title, style: Theme.of(context).textTheme.titleMedium);
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? BrutalistColors.espresso : BrutalistColors.surface,
          borderRadius: BorderRadius.circular(BrutalistTheme.pillRadius),
          border: Border.all(
            color: selected
                ? BrutalistColors.espresso
                : BrutalistColors.hairline,
            width: BrutalistTheme.borderWidth,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected
                ? BrutalistColors.surface
                : BrutalistColors.espresso,
          ),
        ),
      ),
    );
  }
}
