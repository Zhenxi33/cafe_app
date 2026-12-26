import 'package:flutter/material.dart';

import '../../model/order.dart';
import '../../state/cafe_app_state.dart';
import '../theme/cafe_theme.dart';
import '../widgets/cafe_badge.dart';
import '../widgets/cafe_button.dart';
import '../widgets/cafe_card.dart';
import '../widgets/section_band.dart';
import 'order_confirmation_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, required this.state});

  final CafeAppState state;

  double _progressValue(OrderStatus status) {
    switch (status) {
      case OrderStatus.placed:
        return 0.0;
      case OrderStatus.preparing:
        return 0.70;
      case OrderStatus.ready:
      case OrderStatus.completed:
        return 1.0;
    }
  }

  String _itemsPreview(CafeOrder order) {
    return order.items
        .map((item) => '${item.quantity} × ${item.drink.name}')
        .join(', ');
  }

  String _itemCountLabel(int count) => count == 1 ? '1 item' : '$count items';

  void _openOrderDetail(BuildContext context, CafeOrder order) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderConfirmationScreen(state: state, order: order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final inProcessOrders = state.activeOrders;
        final recentOrders = state.completedOrders;
        final hasAnyOrder = state.orderHistory.isNotEmpty;

        return Scaffold(
          appBar: AppBar(title: const Text('My Orders')),
          body: !hasAnyOrder
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: CafeCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: const BoxDecoration(
                              color: CafeColors.softSurface,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.receipt_long_outlined,
                              size: 28,
                              color: CafeColors.caramel,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No orders yet',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Your orders in process and recent pickup receipts will appear here.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 20),
                          CafeButton(
                            label: 'Browse Menu',
                            onPressed: () {
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionBand(
                        title: 'In Process',
                        trailing: '${inProcessOrders.length}',
                      ),
                      if (inProcessOrders.isEmpty)
                        CafeCard(
                          child: Text(
                            'No orders in process right now.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      else
                        Column(
                          children: inProcessOrders.map((order) {
                            final progress = _progressValue(order.status);
                            final percent = '${(progress * 100).round()}%';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GestureDetector(
                                onTap: () => _openOrderDetail(context, order),
                                child: CafeCard(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Order ${order.id} • ${_itemCountLabel(order.totalItems)}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  _itemsPreview(order),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              CafeBadge.forTag(
                                                order.status.label,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                CafeFormatters.price(
                                                  order.total,
                                                ),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            order.status.displayStep,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: CafeColors.espresso,
                                                ),
                                          ),
                                          Text(
                                            percent,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: CafeColors.caramel,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          CafeTheme.pillRadius,
                                        ),
                                        child: LinearProgressIndicator(
                                          value: progress,
                                          minHeight: 6,
                                          color: CafeColors.caramel,
                                          backgroundColor:
                                              CafeColors.softSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      const SizedBox(height: 20),
                      SectionBand(
                        title: 'Recent Orders',
                        trailing: '${recentOrders.length}',
                      ),
                      if (recentOrders.isEmpty)
                        CafeCard(
                          child: Text(
                            'Completed orders will appear here after pickup.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      else
                        Column(
                          children: recentOrders.map((order) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GestureDetector(
                                onTap: () => _openOrderDetail(context, order),
                                child: CafeCard(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Order ${order.id} • ${_itemCountLabel(order.totalItems)}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              _itemsPreview(order),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(fontSize: 12),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              CafeFormatters.orderDate(
                                                order.createdAt,
                                              ),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(fontSize: 11.5),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          CafeBadge.forTag(order.status.label),
                                          const SizedBox(height: 4),
                                          Text(
                                            CafeFormatters.price(order.total),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
