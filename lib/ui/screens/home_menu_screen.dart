import 'package:flutter/material.dart';

import '../../data/mock_drinks.dart';
import '../../model/drink.dart';
import '../../model/order.dart';
import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_card.dart';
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

  String _categoryDisplayName(String category) {
    switch (category) {
      case 'ALL':
        return 'All';
      case 'ESPRESSO':
        return 'Espresso';
      case 'COLD BREW':
        return 'Cold Brew';
      case 'MATCHA':
        return 'Matcha';
      case 'BAKERY':
        return 'Bakery';
      default:
        return category;
    }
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

  void _openMyOrders() {
    final active = widget.state.activeOrders;
    if (active.length > 1) {
      _showActiveOrdersSheet(active);
      return;
    }
    final lastOrder = widget.state.lastOrder;
    if (lastOrder != null) {
      _openLastOrder(lastOrder);
    } else {
      _openCart();
    }
  }

  void _showActiveOrdersSheet(List<CafeOrder> orders) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: BrutalistColors.background,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(
          color: BrutalistColors.hairline,
          width: BrutalistTheme.borderWidth,
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Orders (${orders.length})',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Select an order to view its live pickup tracker',
                  style: Theme.of(sheetContext).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: orders
                          .map(
                            (order) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  _openLastOrder(order);
                                },
                                child: BrutalistCard(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Order ${order.id} • ${order.totalItems} items',
                                              style: Theme.of(sheetContext)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              order.status.displayStep,
                                              style: Theme.of(sheetContext)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          BrutalistBadge.forTag(
                                            order.status.label,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            BrutalistFormatters.price(
                                              order.total,
                                            ),
                                            style: Theme.of(sheetContext)
                                                .textTheme
                                                .labelLarge,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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

  Future<void> _quickAdd(Drink drink) async {
    final isBakery = drink.category == 'BAKERY';
    try {
      await widget.state.addToCart(
        drink: drink,
        size: isBakery ? 'STD' : 'M',
        sugarLevel: isBakery ? 'Standard' : '50%',
        iceLevel: isBakery ? 'N/A' : 'Normal',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${drink.name} added to cart'),
            action: SnackBarAction(
              label: 'View Cart',
              textColor: BrutalistColors.caramel,
              onPressed: _openCart,
            ),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not update cart. Please try again.'),
          ),
        );
    }
  }

  Future<void> _toggleFavorite(String drinkId) async {
    try {
      await widget.state.toggleFavorite(drinkId);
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
    final drinks = _filteredDrinks;

    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final activeOrders = widget.state.activeOrders;

        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context),
                        const SizedBox(height: 16),
                        _buildSearchBar(),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: MockDrinks.categories.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final cat = MockDrinks.categories[index];
                              return _CategoryPill(
                                label: _categoryDisplayName(cat),
                                selected: cat == _selectedCategory,
                                onTap: () =>
                                    setState(() => _selectedCategory = cat),
                              );
                            },
                          ),
                        ),
                        if (activeOrders.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _buildActiveOrderBanner(context, activeOrders),
                        ],
                        const SizedBox(height: 18),
                        SectionBand(
                          title: _selectedCategory == 'ALL'
                              ? 'Featured Items'
                              : _categoryDisplayName(_selectedCategory),
                          trailing: '${drinks.length} items',
                        ),
                      ],
                    ),
                  ),
                ),
                if (drinks.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: BrutalistCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 36,
                              color: BrutalistColors.taupe,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No drinks match "$_searchQuery"',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.crossAxisExtent;
                        final columns = width >= 900
                            ? 4
                            : (width >= 600 ? 3 : 2);
                        final aspectRatio = width >= 600 ? 0.72 : 0.64;

                        return SliverGrid.builder(
                          itemCount: drinks.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: aspectRatio,
                              ),
                          itemBuilder: (context, index) {
                            final drink = drinks[index];
                            final isFav = widget.state.isFavorite(drink.id);
                            return _DrinkGridCard(
                              drink: drink,
                              isFavorite: isFav,
                              onTap: () => _openProductDetail(drink),
                              onToggleFavorite: () => _toggleFavorite(drink.id),
                              onQuickAdd: () => _quickAdd(drink),
                            );
                          },
                        );
                      },
                    ),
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
    final displayName = profile.displayFirstName;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: BrutalistColors.softSurface,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            displayName.substring(0, 1).toUpperCase(),
            style: const TextStyle(
              color: BrutalistColors.espresso,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning,',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontSize: 12),
              ),
              Text(
                '$displayName 👋',
                style: Theme.of(context).textTheme.headlineSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        InkWell(
          onTap: _openCart,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  size: 26,
                  color: BrutalistColors.espresso,
                ),
                if (count > 0)
                  Positioned(
                    right: -5,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: const BoxDecoration(
                        color: BrutalistColors.caramel,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: BrutalistColors.surface,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Search coffee, matcha, bakery...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: BrutalistColors.taupe,
          size: 20,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: _searchController.clear,
                icon: const Icon(
                  Icons.close_rounded,
                  color: BrutalistColors.taupe,
                  size: 18,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildActiveOrderBanner(
    BuildContext context,
    List<CafeOrder> activeOrders,
  ) {
    final latest = activeOrders.first;
    final hasMultiple = activeOrders.length > 1;

    return InkWell(
      onTap: hasMultiple
          ? () => _showActiveOrdersSheet(activeOrders)
          : () => _openLastOrder(latest),
      borderRadius: BorderRadius.circular(BrutalistTheme.cardRadius),
      child: BrutalistCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: BrutalistColors.softSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_cafe_outlined,
                size: 18,
                color: BrutalistColors.caramel,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasMultiple
                        ? '${activeOrders.length} Active Orders'
                        : 'Order ${latest.id} • ${latest.status.displayStep}',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasMultiple
                        ? 'Latest: ${latest.id} • Tap to choose order'
                        : 'Tap to track pickup status',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: BrutalistColors.taupe,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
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
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              active: true,
              onTap: () {},
            ),
            _NavItem(
              icon: Icons.favorite_border_rounded,
              label: 'Favorites',
              active: false,
              onTap: _openFavorites,
            ),
            _NavItem(
              icon: Icons.receipt_long_outlined,
              label: 'My Orders',
              active: false,
              onTap: _openMyOrders,
            ),
            _NavItem(
              icon: Icons.person_outline_rounded,
              label: 'Profile',
              active: false,
              onTap: _openProfile,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected
              ? BrutalistColors.espresso
              : BrutalistColors.softSurface,
          borderRadius: BorderRadius.circular(BrutalistTheme.pillRadius),
          border: Border.all(
            color: selected
                ? BrutalistColors.espresso
                : BrutalistColors.hairline,
            width: BrutalistTheme.borderWidth,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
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

class _DrinkGridCard extends StatelessWidget {
  const _DrinkGridCard({
    required this.drink,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onQuickAdd,
  });

  final Drink drink;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: BrutalistCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  DrinkImageFrame(
                    assetPath: drink.assetPath,
                    width: double.infinity,
                    height: double.infinity,
                    radius: 12,
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: onToggleFavorite,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: BrutalistColors.surface.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: isFavorite
                              ? BrutalistColors.danger
                              : BrutalistColors.espresso,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              drink.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              drink.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontSize: 11.5, height: 1.3),
            ),
            const SizedBox(height: 6),
            Text(
              BrutalistFormatters.price(drink.price),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: drink.badge != null
                        ? BrutalistBadge.forTag(drink.badge!)
                        : BrutalistBadge.forTag(drink.category),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onQuickAdd,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: BrutalistColors.caramel,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 17,
                      color: BrutalistColors.surface,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? BrutalistColors.espresso : BrutalistColors.taupe;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
