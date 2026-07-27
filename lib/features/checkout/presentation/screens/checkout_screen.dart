import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

final _stepProvider    = StateProvider<int>((ref) => 0);
final _paymentProvider = StateProvider<String>((ref) => 'upi');
final _addressProvider = StateProvider<String>((ref) => '');

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l    = AppLocalizations.of(context);
    final step = ref.watch(_stepProvider);

    return PopScope(
      canPop: step == 0,
      onPopInvoked: (didPop) {
        if (!didPop && step > 0) {
          ref.read(_stepProvider.notifier).state = step - 1;
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.checkout),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (step > 0) {
                ref.read(_stepProvider.notifier).state = step - 1;
              } else {
                context.pop();
              }
            },
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: _StepBar(step: step, l: l),
          ),
        ),
        body: IndexedStack(
          index: step,
          children: const [
            _AddressStep(),
            _PaymentStep(),
            _ReviewStep(),
          ],
        ),
      ),
    );
  }
}

// ── Step Bar ─────────────────────────────────────────────────────
class _StepBar extends StatelessWidget {
  final int step;
  final AppLocalizations l;
  const _StepBar({required this.step, required this.l});

  @override
  Widget build(BuildContext context) {
    final steps = [
      l.address,
      l.paymentMethod,
      l.reviewOrder,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Expanded(
              child: Container(height: 2,
                  color: step > i ~/ 2 ? AppColors.primary : AppColors.divider),
            );
          }
          final si = i ~/ 2;
          final done   = step > si;
          final active = step == si;
          return Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 28, height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done || active ? AppColors.primary : AppColors.divider,
              ),
              child: Center(child: done
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : Text('${si + 1}', style: TextStyle(fontSize: 12,
                      fontWeight: FontWeight.w700, fontFamily: 'Poppins',
                      color: active ? Colors.white : AppColors.textHint))),
            ),
            const SizedBox(height: 4),
            Text(steps[si], style: TextStyle(fontSize: 9, fontFamily: 'Poppins',
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                color: active ? AppColors.primary : AppColors.textSecondary)),
          ]);
        }),
      ),
    );
  }
}

// ── Step 1: Address ───────────────────────────────────────────────
class _AddressStep extends ConsumerWidget {
  const _AddressStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l    = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: ref.read(_addressProvider));

    final saved = [
      '🏠 Home — 123 MG Road, Kozhikode, Kerala 673001',
      '💼 Work — Tech Park, Cyberpark, Calicut',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.deliveryAddress, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 20),

        // Saved addresses
        ...saved.map((a) => GestureDetector(
          onTap: () {
            ref.read(_addressProvider.notifier).state = a;
            ctrl.text = a;
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ref.watch(_addressProvider) == a
                  ? AppColors.primarySurface : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: ref.watch(_addressProvider) == a
                    ? AppColors.primary : AppColors.divider,
                width: ref.watch(_addressProvider) == a ? 2 : 1,
              ),
            ),
            child: Row(children: [
              Expanded(child: Text(a, style: Theme.of(context).textTheme.bodyMedium)),
              if (ref.watch(_addressProvider) == a)
                const Icon(Icons.check_circle, color: AppColors.primary, size: 18),
            ]),
          ),
        )),
        const SizedBox(height: 16),

        Text(l.addAddress, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          maxLines: 3,
          style: const TextStyle(fontFamily: 'Poppins'),
          decoration: InputDecoration(
            hintText: l.addressHint,
            prefixIcon: const Padding(
              padding: EdgeInsets.only(bottom: 32),
              child: Icon(Icons.location_on_outlined, size: 18, color: AppColors.textHint),
            ),
          ),
          onChanged: (v) => ref.read(_addressProvider.notifier).state = v,
        ),
        const SizedBox(height: 28),

        ElevatedButton(
          onPressed: () {
            if (ref.read(_addressProvider).isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Please select or enter a delivery address'),
                backgroundColor: AppColors.error,
              ));
              return;
            }
            ref.read(_stepProvider.notifier).state = 1;
          },
          child: const Text('Continue to Payment'),
        ),
      ]),
    );
  }
}

// ── Step 2: Payment ───────────────────────────────────────────────
class _PaymentStep extends ConsumerWidget {
  const _PaymentStep();

  static const _methods = [
    ('upi',        '📱', 'UPI',             'Google Pay, PhonePe, Paytm'),
    ('card',       '💳', 'Card',            'Visa, Mastercard, RuPay'),
    ('cod',        '💵', 'Cash on Delivery','Pay when you receive'),
    ('wallet',     '👛', 'Wallet',          'Paytm, Amazon Pay'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l        = AppLocalizations.of(context);
    final selected = ref.watch(_paymentProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.paymentMethod, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 20),

        ..._methods.map((m) => GestureDetector(
          onTap: () => ref.read(_paymentProvider.notifier).state = m.$1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkSurface : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected == m.$1 ? AppColors.primary : AppColors.divider,
                width: selected == m.$1 ? 2 : 1,
              ),
            ),
            child: Row(children: [
              Text(m.$2, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.$3, style: Theme.of(context).textTheme.titleSmall),
                Text(m.$4, style: Theme.of(context).textTheme.bodySmall),
              ])),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 20, height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected == m.$1 ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: selected == m.$1 ? AppColors.primary : AppColors.divider,
                    width: 2,
                  ),
                ),
                child: selected == m.$1
                    ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
              ),
            ]),
          ),
        )),
        const SizedBox(height: 24),

        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => ref.read(_stepProvider.notifier).state = 0,
            child: Text(l.back),
          )),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: ElevatedButton(
            onPressed: () => ref.read(_stepProvider.notifier).state = 2,
            child: Text(l.reviewOrder),
          )),
        ]),
      ]),
    );
  }
}

// ── Step 3: Review ────────────────────────────────────────────────
class _ReviewStep extends ConsumerWidget {
  const _ReviewStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l        = AppLocalizations.of(context);
    final cart     = ref.watch(cartProvider);
    final address  = ref.watch(_addressProvider);
    final payment  = ref.watch(_paymentProvider);
    final payLabel = {'upi': 'UPI Payment', 'card': 'Card Payment',
      'cod': 'Cash on Delivery', 'wallet': 'Wallet Payment'}[payment]!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.reviewOrder, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),

        _ReviewBox(title: 'Delivery Address', child: Text(address,
            style: Theme.of(context).textTheme.bodyMedium)),

        const SizedBox(height: 10),

        _ReviewBox(title: 'Items (${cart.itemCount})',
          child: Column(children: cart.items.map((i) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Expanded(child: Text(i.food.name,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textPrimary),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
              Text('×${i.quantity}  ₹${i.total.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ]),
          )).toList()),
        ),

        const SizedBox(height: 10),
        _ReviewBox(title: l.paymentMethod,
          child: Text(payLabel, style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600))),

        const SizedBox(height: 10),
        _ReviewBox(title: 'Bill Summary', child: Column(children: [
          _BillRow(l.subtotal,   '₹${cart.subtotal.toStringAsFixed(0)}'),
          _BillRow(l.deliveryFee, cart.deliveryFee == 0 ? l.free : '₹${cart.deliveryFee.toStringAsFixed(0)}'),
          _BillRow(l.platformFee, '₹${cart.platformFee.toStringAsFixed(0)}'),
          if (cart.promoDiscount > 0)
            _BillRow(l.discount, '-₹${cart.discountAmt.toStringAsFixed(0)}',
                color: AppColors.error),
          const Divider(height: 16),
          Row(children: [
            Text(l.total, style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            Text('₹${cart.total.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
          ]),
        ])),

        const SizedBox(height: 28),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => ref.read(_stepProvider.notifier).state = 1,
            child: Text(l.back),
          )),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: ElevatedButton(
            onPressed: () {
              final orderId = const Uuid().v4().substring(0, 8).toUpperCase();
              ref.read(cartProvider.notifier).clearCart();
              ref.read(_stepProvider.notifier).state = 0;
              // go() replaces the stack so back → home
              context.go('${AppRoutes.orderSuccess}/$orderId');
            },
            child: Text(l.placeOrder),
          )),
        ]),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _ReviewBox extends StatelessWidget {
  final String title;
  final Widget child;
  const _ReviewBox({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkSurface : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.divider)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      child,
    ]),
  );
}

class _BillRow extends StatelessWidget {
  final String label, value;
  final Color? color;
  const _BillRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const Spacer(),
      Text(value, style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(fontWeight: FontWeight.w600, color: color)),
    ]),
  );
}
