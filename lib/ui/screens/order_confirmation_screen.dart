import 'dart:async';

import 'package:flutter/material.dart';

import '../../model/order.dart';
import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/brutalist_card.dart';

class OrderConfirmationScreen extends StatefulWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.state,
    required this.order,
  });

  final CafeAppState state;
  final CafeOrder order;

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  late CafeOrder _order;
  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _startSimulatedProgress();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  void _startSimulatedProgress() {
    if (_order.status == OrderStatus.ready ||
        _order.status == OrderStatus.completed) {
      return;
    }

    _statusTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      if (!mounted) return;
      final next = widget.state.orderService.nextSimulatedStatus(_order.status);
      if (next == null) {
        _statusTimer?.cancel();
        return;
      }
      final updated = await widget.state.updateOrderStatus(_order, next);
      if (!mounted) return;
      setState(() => _order = updated);
      if (next == OrderStatus.ready) {
        _statusTimer?.cancel();
      }
    });
  }

  Future<void> _markAsReceived() async {
    _statusTimer?.cancel();
    final completed = await widget.state.markOrderAsReceived(_order);
    if (!mounted) return;
    setState(() => _order = completed);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order ${_order.id} marked as received')),
    );
  }

  int get _activeStepIndex {
    switch (_order.status) {
      case OrderStatus.placed:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.ready:
        return 2;
      case OrderStatus.completed:
        return 3;
    }
  }

  double get _progressValue {
    switch (_order.status) {
      case OrderStatus.placed:
        return 0.35;
      case OrderStatus.preparing:
        return 0.70;
      case OrderStatus.ready:
      case OrderStatus.completed:
        return 1.0;
    }
  }

  String get _progressPercent => '${(_progressValue * 100).round()}%';

  String get _headlineStatus {
    switch (_order.status) {
      case OrderStatus.placed:
        return 'ORDER RECEIVED ☕';
      case OrderStatus.preparing:
        return 'PREPARING YOUR ORDER ☕';
      case OrderStatus.ready:
        return 'READY FOR PICKUP ☕';
      case OrderStatus.completed:
        return 'ORDER COMPLETED ✓';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = _order.status == OrderStatus.completed;
    final placedTime = BrutalistFormatters.orderTime(_order.createdAt);
    final estimateTime = BrutalistFormatters.orderTime(
      _order.createdAt.add(const Duration(minutes: 10)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              'Order ${_order.id}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              isCompleted ? 'Order Completed' : 'Order Confirmed',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrutalistCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _headlineStatus,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isCompleted
                        ? 'Picked up at Cafe Bliss Counter • ${_order.paymentMethod}'
                        : 'Ready in ~6 minutes • Pickup Counter',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Divider(height: 24),
                  _TimelineStep(
                    title: 'Order Placed',
                    subtitle: placedTime,
                    completed: _activeStepIndex >= 0,
                    active: _activeStepIndex == 0,
                  ),
                  _TimelineStep(
                    title: 'Brewing & Preparing',
                    trailing: _progressPercent,
                    completed: _activeStepIndex >= 2,
                    active: _activeStepIndex == 1,
                    progressBar: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        BrutalistTheme.pillRadius,
                      ),
                      child: LinearProgressIndicator(
                        value: _progressValue,
                        minHeight: 6,
                        color: BrutalistColors.caramel,
                        backgroundColor: BrutalistColors.softSurface,
                      ),
                    ),
                  ),
                  _TimelineStep(
                    title: 'Ready for Pickup',
                    subtitle: isCompleted
                        ? 'Received & enjoyed'
                        : 'Estimate $estimateTime',
                    completed: _activeStepIndex >= 2,
                    active: _activeStepIndex == 2,
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            BrutalistCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ..._order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.quantity} × ${item.drink.name}',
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
                            '(${BrutalistFormatters.price(item.totalPrice)})',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        BrutalistFormatters.price(_order.total),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (!isCompleted) ...[
              BrutalistButton(
                label: 'Mark as Received',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _markAsReceived,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap when you have received your order',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                ),
              ),
            ] else
              const BrutalistButton(
                label: 'Order Received & Completed',
                icon: Icons.verified_outlined,
                onPressed: null,
              ),
            const SizedBox(height: 12),
            BrutalistButton(
              label: 'Back to Home Menu',
              variant: BrutalistButtonVariant.outlined,
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    this.subtitle,
    this.trailing,
    this.progressBar,
    required this.completed,
    required this.active,
    this.isLast = false,
  });

  final String title;
  final String? subtitle;
  final String? trailing;
  final Widget? progressBar;
  final bool completed;
  final bool active;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Widget dot;
    if (completed) {
      dot = Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(
          color: BrutalistColors.caramel,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 13,
          color: BrutalistColors.surface,
        ),
      );
    } else if (active) {
      dot = Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: BrutalistColors.softSurface,
          shape: BoxShape.circle,
          border: Border.all(color: BrutalistColors.caramel, width: 1.5),
        ),
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: BrutalistColors.caramel,
            shape: BoxShape.circle,
          ),
        ),
      );
    } else {
      dot = Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: BrutalistColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: BrutalistColors.hairline, width: 1.5),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            dot,
            if (!isLast)
              Container(
                width: 1.5,
                height: progressBar != null ? 44 : 32,
                color: completed || active
                    ? BrutalistColors.caramel
                    : BrutalistColors.hairline,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: active || completed
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        trailing!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: BrutalistColors.caramel,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                    ),
                  ),
                ],
                if (progressBar != null) ...[
                  const SizedBox(height: 8),
                  progressBar!,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
