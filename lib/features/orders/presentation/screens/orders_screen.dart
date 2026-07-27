import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

// ── Demo Orders Data ──────────────────────────────────────────────
final _demoOrders = [
  _Order('A1B2C3', 'Delivered', '₹486', '12 Apr 2025',
      ['🍕 Pepperoni Pizza', '🥤 Coke'], 'Pizza Palace'),
  _Order('D4E5F6', 'Out for Delivery', '₹299', '20 Apr 2025',
      ['🍔 Double Burger'], 'Burger Hub'),
  _Order('G7H8I9', 'Preparing', '₹654', '22 Apr 2025',
      ['🍗 Fried Chicken', '🍰 Chocolate Cake'], 'KFC Inspired'),
  _Order('J1K2L3', 'Cancelled', '₹150', '10 Apr 2025',
      ['🥪 Club Sandwich'], 'Sandwich Corner'),
  _Order('M4N5O6', 'Delivered', '₹920', '05 Apr 2025',
      ['🥩 BBQ Steak', '🥤 Lemonade', '🍞 Garlic Bread'], 'The Grill House'),
];

class _Order {
  final String id, status, amount, date, restaurant;
  final List<String> items;
  const _Order(this.id, this.status, this.amount, this.date, this.items,
      this.restaurant);
}

Color _statusColor(String s) {
  switch (s) {
    case 'Delivered':
      return AppColors.success;
    case 'Out for Delivery':
      return AppColors.info;
    case 'Preparing':
      return AppColors.warning;
    case 'Cancelled':
      return AppColors.error;
    default:
      return AppColors.textSecondary;
  }
}

Color _statusBg(String s) {
  switch (s) {
    case 'Delivered':
      return AppColors.successLight;
    case 'Out for Delivery':
      return AppColors.infoLight;
    case 'Preparing':
      return AppColors.warningLight;
    case 'Cancelled':
      return AppColors.errorLight;
    default:
      return AppColors.surfaceVariant;
  }
}

// ─────────────────────────────────────────────────────────────────
// Orders Screen
// ─────────────────────────────────────────────────────────────────
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: Text(l.myOrders),
      ),
      body: _demoOrders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🧾', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(l.noOrders,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(l.noOrdersSub,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.home),
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(200, 48)),
                    child: const Text('Order Food'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _demoOrders.length,
              itemBuilder: (context, index) {
                final o = _demoOrders[index];
                return _OrderCard(
                  order: o,
                  onTap: () => context
                      .push('${AppRoutes.orderDetail}/${o.id}'),
                );
              },
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final _Order order;
  final VoidCallback onTap;
  const _OrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.restaurant,
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text('#${order.id}',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: AppColors.textSecondary)),
                  ]),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _statusBg(order.status),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(order.status,
                  style: TextStyle(
                      color: _statusColor(order.status),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins')),
            ),
          ]),
          const SizedBox(height: 12),
          // Items
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: order.items
                .map((i) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(i,
                          style:
                              Theme.of(context).textTheme.labelSmall),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.calendar_today_outlined,
                size: 13, color: AppColors.textHint),
            const SizedBox(width: 4),
            Text(order.date,
                style: Theme.of(context).textTheme.labelSmall),
            const Spacer(),
            Text(order.amount,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(color: AppColors.primary)),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right,
                size: 16, color: AppColors.textHint),
          ]),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Order Detail Screen
// ─────────────────────────────────────────────────────────────────
class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = _demoOrders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => _demoOrders.first,
    );

    final steps = [
      _TrackStep('Order Placed', '12:30 PM', true, Icons.check_circle),
      _TrackStep(
          'Confirmed by Restaurant', '12:32 PM', true, Icons.store_outlined),
      _TrackStep('Preparing Food', '12:35 PM',
          order.status != 'Cancelled', Icons.outdoor_grill_outlined),
      _TrackStep(
          'Out for Delivery',
          '12:55 PM',
          order.status == 'Delivered' ||
              order.status == 'Out for Delivery',
          Icons.delivery_dining_outlined),
      _TrackStep('Delivered', '1:10 PM',
          order.status == 'Delivered', Icons.home_outlined),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _statusBg(order.status),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  Icon(_statusIcon(order.status),
                      color: _statusColor(order.status), size: 24),
                  const SizedBox(width: 12),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.status,
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: _statusColor(order.status))),
                        Text('Est. delivery: 25-35 mins',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: _statusColor(order.status)
                                    .withOpacity(0.8))),
                      ]),
                ]),
              ),
              const SizedBox(height: 16),

              // Tracking timeline
              _SectionCard(
                title: 'Order Tracking',
                child: Column(
                  children: List.generate(
                    steps.length,
                    (i) => _TrackRow(
                        step: steps[i],
                        isLast: i == steps.length - 1),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Order items
              _SectionCard(
                title: 'Items Ordered',
                child: Column(
                  children: order.items
                      .map((item) => Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 6),
                            child: Row(children: [
                              Text(item,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium),
                              const Spacer(),
                              Text('₹${(150 + order.items.indexOf(item) * 50)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                          fontWeight: FontWeight.w600)),
                            ]),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),

              // Delivery address
              _SectionCard(
                title: 'Delivery Address',
                child: Row(children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.home_outlined,
                        color: AppColors.primary, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Home',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall),
                          Text(
                              '123 MG Road, Kozhikode, Kerala 673001',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall),
                        ]),
                  ),
                ]),
              ),
              const SizedBox(height: 12),

              // Bill summary
              _SectionCard(
                title: 'Bill Summary',
                child: Column(children: [
                  _BillLine('Subtotal', order.amount),
                  _BillLine('Delivery Fee', '₹29'),
                  _BillLine('Platform Fee', '₹5'),
                  const Divider(height: 16),
                  Row(children: [
                    Text('Total',
                        style: Theme.of(context).textTheme.titleSmall),
                    const Spacer(),
                    Text(order.amount,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700)),
                  ]),
                ]),
              ),
              const SizedBox(height: 20),

              // Reorder button
              if (order.status == 'Delivered')
                ElevatedButton.icon(
                  onPressed: () => context.go(AppRoutes.home),
                  icon: const Icon(Icons.replay_outlined, size: 18),
                  label: const Text('Reorder'),
                ),
              if (order.status == 'Preparing' ||
                  order.status == 'Out for Delivery')
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.support_agent_outlined,
                      size: 18),
                  label: const Text('Contact Support'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side:
                          const BorderSide(color: AppColors.error)),
                ),
              const SizedBox(height: 24),
            ]),
      ),
    );
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'Delivered':
        return Icons.check_circle_outline;
      case 'Out for Delivery':
        return Icons.delivery_dining_outlined;
      case 'Preparing':
        return Icons.outdoor_grill_outlined;
      case 'Cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }
}

class _TrackStep {
  final String label, time;
  final bool done;
  final IconData icon;
  const _TrackStep(this.label, this.time, this.done, this.icon);
}

class _TrackRow extends StatelessWidget {
  final _TrackStep step;
  final bool isLast;
  const _TrackRow({required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: step.done ? AppColors.success : AppColors.surfaceVariant,
          ),
          child: Icon(step.done ? Icons.check : step.icon,
              size: 14,
              color: step.done ? Colors.white : AppColors.textHint),
        ),
        if (!isLast)
          Container(
              width: 2,
              height: 28,
              color: step.done
                  ? AppColors.successLight
                  : AppColors.divider),
      ]),
      const SizedBox(width: 12),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(step.label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: step.done
                          ? AppColors.textPrimary
                          : AppColors.textHint)),
              Text(step.time,
                  style: Theme.of(context).textTheme.labelSmall),
              if (!isLast) const SizedBox(height: 8),
            ]),
      ),
    ]);
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class _BillLine extends StatelessWidget {
  final String label, value;
  const _BillLine(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textSecondary)),
          const Spacer(),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ]),
      );
}
