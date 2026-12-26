import 'package:flutter/material.dart';

import '../../data/mock_drinks.dart';
import '../../model/drink.dart';
import '../../model/order.dart';
import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/drink_image_frame.dart';
import '../widgets/section_band.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'order_confirmation_screen.dart';
import 'product_detail_screen.dart';
import 'profile_settings_screen.dart';

class HomeMenuScreen extends StatefulWidget {
  const HomeMenuScreen({super.key, required this.state});

  final CafeAppState state;

  @override
  State<HomeMenuScreen> createState() => _HomeMenuScreenState();
}

class _HomeMenuScreenState extends State<HomeMenuScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'ALL';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() => _searchQuery = _searchController.text.trim().toLowerCase());
  }

  List<Drink> get _featuredDrinks =>
      MockDrinks.items.where((drink) => drink.isFeatured).toList();

  List<Drink> get _filteredDrinks {
    return MockDrinks.items.where((drink) {
      final matchesCategory =
          _selectedCategory == 'ALL' || drink.category == _selectedCategory;
      final matchesQuery =
          _searchQuery.isEmpty ||
          drink.name.toLowerCase().contains(_searchQuery) ||
          drink.category.toLowerCase().contains(_searchQuery);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _openProductDetail(Drink drink) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(state: widget.state, drink: drink),
      ),
    );
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CartScreen(state: widget.state)),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FavoritesScreen(state: widget.state),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileSettingsScreen(state: widget.state),
      ),
    );
  }

  void _openLastOrder(CafeOrder order) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            OrderConfirmationScreen(state: widget.state, order: order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final drinks = _filteredDrinks;
    final featured = _featuredDrinks;

    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context),
                      _buildSearchRow(),
                      _buildPromoOrOrderBanner(context),
                      if (_searchQuery.isEmpty &&
                          _selectedCategory == 'ALL') ...[
                        SectionBand(
                          title: 'FEATURED PICKS',
                          trailing: '[ ${featured.length} ITEMS ]',
                          topBorder: false,
                        ),
                        SizedBox(
                          height: 214,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: featured.length,
                            itemBuilder: (context, index) => _FeaturedDrinkCell(
                              drink: featured[index],
                              onTap: () => _openProductDetail(featured[index]),
                            ),
                          ),
                        ),
                        const Divider(),
                      ],
                      SectionBand(
                        title: 'CATEGORIES',
                        trailing: '[ $_selectedCategory ]',
                        topBorder: false,
                      ),
                      SizedBox(
                        height: 44,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: MockDrinks.categories.length,
                          itemBuilder: (context, index) {
                            final cat = MockDrinks.categories[index];
                            return _CategoryCell(
                              label: cat,
                              selected: cat == _selectedCategory,
                              onTap: () =>
                                  setState(() => _selectedCategory = cat),
                            );
                          },
                        ),
                      ),
                      const Divider(),
                      SectionBand(
                        title: _selectedCategory == 'ALL'
                            ? 'FULL MENU'
                            : _selectedCategory,
                        trailing: '[ ${drinks.length} ITEMS ]',
                        topBorder: false,
                      ),
                    ],
                  ),
                ),
                if (drinks.isEmpty)
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: BrutalistColors.black,
                            width: BrutalistTheme.borderWidth,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '[ NO MATCHES FOR "$_searchQuery" ]',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                  )
                else
                  SliverList.builder(
                    itemCount: drinks.length,
                    itemBuilder: (context, index) {
                      final drink = drinks[index];
                      final isFav = widget.state.isFavorite(drink.id);
                      return _MenuDrinkRow(
                        drink: drink,
                        isFavorite: isFav,
                        onTap: () => _openProductDetail(drink),
                        onToggleFavorite: () =>
                            widget.state.toggleFavorite(drink.id),
                      );
                    },
                  ),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final profile = widget.state.profile;
    final count = widget.state.cartItemCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: BrutalistColors.concrete,
        border: Border(
          bottom: BorderSide(
            color: BrutalistColors.black,
            width: BrutalistTheme.borderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HEY ${profile.firstName}!',
                  style: Theme.of(context).textTheme.headlineSmall,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'CAFE BLISS // MENU',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: BrutalistTheme.monoFont,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: _openCart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              color: BrutalistColors.black,
              child: Text(
                '[ CART: $count ]',
                style: const TextStyle(
                  fontFamily: BrutalistTheme.monoFont,
                  color: BrutalistColors.background,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 0.7,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: BrutalistColors.black,
            width: BrutalistTheme.borderWidth,
          ),
        ),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'SEARCH ESPRESSO, MATCHA, PASTRY...',
          prefixIcon: const Icon(
            Icons.search_sharp,
            color: BrutalistColors.black,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: _searchController.clear,
                  icon: const Icon(
                    Icons.close_sharp,
                    color: BrutalistColors.black,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildPromoOrOrderBanner(BuildContext context) {
    final activeOrder = widget.state.lastOrder;
    if (activeOrder != null && activeOrder.status != OrderStatus.completed) {
      return InkWell(
        onTap: () => _openLastOrder(activeOrder),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: BrutalistColors.black,
            border: Border(
              bottom: BorderSide(
                color: BrutalistColors.black,
                width: BrutalistTheme.borderWidth,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '[ LIVE ORDER ${activeOrder.id} ] — ${activeOrder.status.displayStep.toUpperCase()}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: BrutalistTheme.monoFont,
                    color: BrutalistColors.background,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_sharp,
                size: 16,
                color: BrutalistColors.background,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: BrutalistColors.concrete,
        border: Border(
          bottom: BorderSide(
            color: BrutalistColors.black,
            width: BrutalistTheme.borderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          const BrutalistBadge(label: 'DROP', accentRed: true),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '18H COLD BREW & CEREMONIAL MATCHA — ORDER AHEAD',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: BrutalistColors.surface,
        border: Border(
          top: BorderSide(
            color: BrutalistColors.black,
            width: BrutalistTheme.borderWidth,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _NavCell(
              label: 'MENU',
              active: true,
              hasRightBorder: true,
              onTap: () {},
            ),
            _NavCell(
              label: 'SAVED',
              active: false,
              hasRightBorder: true,
              onTap: _openFavorites,
            ),
            _NavCell(
              label: 'CART',
              active: false,
              hasRightBorder: true,
              onTap: _openCart,
            ),
            _NavCell(
              label: 'PROFILE',
              active: false,
              hasRightBorder: false,
              onTap: _openProfile,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCell extends StatelessWidget {
  const _CategoryCell({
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
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? BrutalistColors.black : BrutalistColors.surface,
          border: const Border(
            right: BorderSide(
              color: BrutalistColors.black,
              width: BrutalistTheme.borderWidth,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: BrutalistTheme.monoFont,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: selected
                ? BrutalistColors.background
                : BrutalistColors.black,
          ),
        ),
      ),
    );
  }
}

class _FeaturedDrinkCell extends StatelessWidget {
  const _FeaturedDrinkCell({required this.drink, required this.onTap});

  final Drink drink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 176,
        decoration: const BoxDecoration(
          color: BrutalistColors.surface,
          border: Border(
            right: BorderSide(
              color: BrutalistColors.black,
              width: BrutalistTheme.borderWidth,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                DrinkImageFrame(
                  imageUrl: drink.imageUrl,
                  assetPath: drink.assetPath,
                  width: double.infinity,
                  height: 128,
                ),
                if (drink.badge != null)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: BrutalistBadge.forTag(drink.badge!),
                  ),
              ],
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    drink.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        BrutalistFormatters.price(drink.price),
                        style: const TextStyle(
                          fontFamily: BrutalistTheme.monoFont,
                          color: BrutalistColors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          drink.category,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: BrutalistTheme.monoFont,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: BrutalistColors.textSecondary,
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
  }
}

class _MenuDrinkRow extends StatelessWidget {
  const _MenuDrinkRow({
    required this.drink,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Drink drink;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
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
                width: 104,
                height: 108,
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
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          GestureDetector(
                            onTap: onToggleFavorite,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite_sharp
                                    : Icons.favorite_border_sharp,
                                color: isFavorite
                                    ? BrutalistColors.red
                                    : BrutalistColors.black,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        drink.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            BrutalistFormatters.price(drink.price),
                            style: const TextStyle(
                              fontFamily: BrutalistTheme.monoFont,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: BrutalistColors.black,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: drink.badge != null
                                ? BrutalistBadge.forTag(drink.badge!)
                                : BrutalistBadge(label: drink.category),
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
  }
}

class _NavCell extends StatelessWidget {
  const _NavCell({
    required this.label,
    required this.active,
    required this.hasRightBorder,
    required this.onTap,
  });

  final String label;
  final bool active;
  final bool hasRightBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: active ? BrutalistColors.black : BrutalistColors.surface,
            border: hasRightBorder
                ? const Border(
                    right: BorderSide(
                      color: BrutalistColors.black,
                      width: BrutalistTheme.borderWidth,
                    ),
                  )
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: BrutalistTheme.monoFont,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: active
                  ? BrutalistColors.background
                  : BrutalistColors.black,
            ),
          ),
        ),
      ),
    );
  }
}
