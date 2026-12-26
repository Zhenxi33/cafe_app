import 'dart:async';

import 'package:flutter/material.dart';

import '../../model/order.dart';
import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/section_band.dart';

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
      SnackBar(content: Text('[ ORDER ${_order.id} COMPLETED ]')),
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

  @override
  Widget build(BuildContext context) {
    final isCompleted = _order.status == OrderStatus.completed;

    return Scaffold(
      appBar: AppBar(title: Text('[ ORDER ${_order.id} ]')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCompleted
                    ? BrutalistColors.black
                    : BrutalistColors.concrete,
                border: const Border(
                  bottom: BorderSide(
                    color: BrutalistColors.black,
                    width: BrutalistTheme.borderWidth,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BrutalistBadge.forTag(_order.status.label),
                  const SizedBox(height: 10),
                  Text(
                    _order.status.displayStep.toUpperCase(),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: isCompleted
                          ? BrutalistColors.background
                          : BrutalistColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    BrutalistFormatters.orderDate(_order.createdAt),
                    style: TextStyle(
                      fontFamily: BrutalistTheme.monoFont,
                      fontSize: 11.5,
                      color: isCompleted
                          ? BrutalistColors.concrete
                          : BrutalistColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SectionBand(title: 'STATUS TIMELINE', topBorder: false),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _TimelineRow(
                    stepCode: '01',
                    title: 'ORDER PLACED',
                    subtitle: 'Ticket ${_order.id} received.',
                    done: _activeStepIndex >= 0,
                  ),
                  _TimelineRow(
                    stepCode: '02',
                    title: 'BREWING & CRAFTING',
                    subtitle: 'Barista is preparing your order.',
                    done: _activeStepIndex >= 1,
                  ),
                  _TimelineRow(
                    stepCode: '03',
                    title: 'READY AT COUNTER',
                    subtitle: 'Collect at Cafe Bliss Counter.',
                    done: _activeStepIndex >= 2,
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SectionBand(title: 'RECEIPT'),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TICKET ${_order.id}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      BrutalistBadge(label: _order.paymentMethod),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'PICKUP // CAFE BLISS COUNTER',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Divider(height: 20),
                  ..._order.items.map(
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
                        'TOTAL PAID',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        BrutalistFormatters.price(_order.total),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (!isCompleted)
                    BrutalistButton(
                      label: '[ MARK AS RECEIVED ]',
                      onPressed: _markAsReceived,
                    )
                  else
                    const BrutalistButton(
                      label: '[ ORDER RECEIVED & COMPLETED ]',
                      onPressed: null,
                    ),
                  const SizedBox(height: 10),
                  BrutalistButton(
                    label: '[ BACK TO HOME MENU ]',
                    variant: BrutalistButtonVariant.outlined,
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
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

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.stepCode,
    required this.title,
    required this.subtitle,
    required this.done,
    this.isLast = false,
  });

  final String stepCode;
  final String title;
  final String subtitle;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? BrutalistColors.black : BrutalistColors.surface,
                border: Border.all(
                  color: BrutalistColors.black,
                  width: BrutalistTheme.borderWidth,
                ),
              ),
              child: Text(
                done ? 'X' : stepCode,
                style: TextStyle(
                  fontFamily: BrutalistTheme.monoFont,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: done
                      ? BrutalistColors.background
                      : BrutalistColors.black,
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 1.5,
                height: 34,
                color: BrutalistColors.black,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
