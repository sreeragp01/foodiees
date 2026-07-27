import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/cart_provider.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});
  @override ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _promoCtrl = TextEditingController();

  @override
  void dispose() { _promoCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l    = AppLocalizations.of(context);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('${l.myCart} (${cart.itemCount})'),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context),
              child: Text(l.clearCart, style: const TextStyle(color: AppColors.error)),
            ),
        ],
      ),
      body: cart.isEmpty
          ? _buildEmpty(context, l)
          : Column(children: [
              Expanded(child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ...cart.items.map((item) => _CartTile(
                    item: item,
                    onRemove: () => ref.read(cartProvider.notifier).removeItem(item.food.id),
                    onQty: (q) => ref.read(cartProvider.notifier).updateQty(item.food.id, q),
                  )),
                  const SizedBox(height: 12),
                  // Promo
                  _PromoSection(
                    ctrl: _promoCtrl,
                    applied: cart.promoCode,
                    onApply: () {
                      ref.read(cartProvider.notifier).applyPromo(_promoCtrl.text);
                      FocusScope.of(context).unfocus();
                    },
                    onRemove: () { ref.read(cartProvider.notifier).removePromo(); _promoCtrl.clear(); },
                  ),
                  const SizedBox(height: 12),
                  // Summary
                  _SummaryCard(cart: cart, l: l),
                  const SizedBox(height: 8),
                ],
              )),
              // CTA
              Container(
                padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkSurface : AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.divider))),
                child: ElevatedButton(
                  onPressed: () => context.push(AppRoutes.checkout),
                  child: Text('${l.proceedToCheckout} · ₹${cart.total.toStringAsFixed(0)}'),
                ),
              ),
            ]),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Clear Cart'),
      content: const Text('Remove all items from cart?'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, minimumSize: Size.zero),
          onPressed: () { ref.read(cartProvider.notifier).clearCart(); Navigator.pop(context); },
          child: const Text('Clear'),
        ),
      ],
    ));
  }

  Widget _buildEmpty(BuildContext context, AppLocalizations l) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🛒', style: TextStyle(fontSize: 72)),
      const SizedBox(height: 16),
      Text(l.emptyCart, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      Text(l.emptyCartSub, style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: AppColors.textSecondary)),
      const SizedBox(height: 28),
      ElevatedButton(
        onPressed: () => context.go(AppRoutes.home),
        style: ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
        child: Text(l.startOrdering),
      ),
    ]));
  }
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onRemove;
  final ValueChanged<int> onQty;
  const _CartTile({required this.item, required this.onRemove, required this.onQty});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider)),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: CachedNetworkImage(imageUrl: item.food.image,
            width: 72, height: 72, fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(width: 72, height: 72,
                color: AppColors.surfaceVariant,
                child: const Center(child: Text('🍴', style: TextStyle(fontSize: 28))))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.food.name, style: Theme.of(context).textTheme.titleSmall,
              maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text('₹${item.food.price.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(children: [
            Text('Total: ₹${item.total.toStringAsFixed(0)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            _QtyCtrl(qty: item.quantity, onDec: () => onQty(item.quantity - 1),
                onInc: () => onQty(item.quantity + 1)),
          ]),
        ])),
        const SizedBox(width: 8),
        GestureDetector(onTap: onRemove,
          child: const Icon(Icons.close, size: 16, color: AppColors.textHint)),
      ]),
    );
  }
}

class _QtyCtrl extends StatelessWidget {
  final int qty;
  final VoidCallback onDec, onInc;
  const _QtyCtrl({required this.qty, required this.onDec, required this.onInc});

  @override
  Widget build(BuildContext context) {
    return Container(height: 28,
      decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        GestureDetector(onTap: onDec,
          child: Container(width: 26, height: 28,
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.remove, size: 13))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Poppins'))),
        GestureDetector(onTap: onInc,
          child: Container(width: 26, height: 28,
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.add, size: 13))),
      ]),
    );
  }
}

class _PromoSection extends StatelessWidget {
  final TextEditingController ctrl;
  final String? applied;
  final VoidCallback onApply, onRemove;
  const _PromoSection({required this.ctrl, required this.applied, required this.onApply, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.local_offer_outlined, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text('Promo Code', style: Theme.of(context).textTheme.titleSmall),
        ]),
        const SizedBox(height: 10),
        if (applied != null)
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.secondaryLight, borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 16),
              const SizedBox(width: 8),
              Text('$applied applied!', style: const TextStyle(color: AppColors.success,
                  fontWeight: FontWeight.w600, fontFamily: 'Poppins')),
              const Spacer(),
              GestureDetector(onTap: onRemove, child: const Icon(Icons.close, size: 16, color: AppColors.success)),
            ]))
        else
          Row(children: [
            Expanded(child: TextField(controller: ctrl,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(fontFamily: 'Poppins'),
                decoration: const InputDecoration(hintText: 'FOODY10, HUNGRY20...',
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)))),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: onApply,
                style: ElevatedButton.styleFrom(minimumSize: const Size(80, 46), padding: EdgeInsets.zero),
                child: const Text('Apply')),
          ]),
      ]),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final CartState cart;
  final AppLocalizations l;
  const _SummaryCard({required this.cart, required this.l});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider)),
      child: Column(children: [
        _Row(l.subtotal, '₹${cart.subtotal.toStringAsFixed(0)}'),
        const SizedBox(height: 6),
        _Row(l.deliveryFee,
            cart.deliveryFee == 0 ? l.free : '₹${cart.deliveryFee.toStringAsFixed(0)}',
            valColor: cart.deliveryFee == 0 ? AppColors.success : null),
        const SizedBox(height: 6),
        _Row(l.platformFee, '₹${cart.platformFee.toStringAsFixed(0)}'),
        if (cart.promoDiscount > 0) ...[
          const SizedBox(height: 6),
          _Row(l.discount, '-₹${cart.discountAmt.toStringAsFixed(0)}', valColor: AppColors.error),
        ],
        const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
        Row(children: [
          Text(l.total, style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          Text('₹${cart.total.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  final Color? valColor;
  const _Row(this.label, this.value, {this.valColor});

  @override
  Widget build(BuildContext context) => Row(children: [
    Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
    const Spacer(),
    Text(value, style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600, color: valColor ?? AppColors.textPrimary)),
  ]);
}
