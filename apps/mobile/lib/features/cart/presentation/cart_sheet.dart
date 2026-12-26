import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_food_image.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../menu/models/menu_models.dart';
import '../providers/cart_provider.dart';

Future<void> showCartSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const CartSheet(),
  );
}

class CartSheet extends ConsumerStatefulWidget {
  const CartSheet({super.key});

  @override
  ConsumerState<CartSheet> createState() => _CartSheetState();
}

class _CartSheetState extends ConsumerState<CartSheet> {
  final TextEditingController _couponCtrl = TextEditingController();
  bool _checking = false;

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    final code = _couponCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() => _checking = true);
    final res = await ref.read(cartProvider.notifier).applyCoupon(code);
    if (mounted) {
      setState(() => _checking = false);
      showR7Toast(
        context,
        res.messageAr,
        tone: res.valid ? R7ToastTone.success : R7ToastTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF121212) : R7Colors.cream;
    final surface = isDark ? const Color(0xFF181818) : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.1);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.90,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: surface,
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : R7Colors.night)
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.shopping_bag_rounded, color: R7Colors.brandRed),
                          SizedBox(width: 8),
                          Text('سلة الطلب',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: border),
              ],
            ),
          ),

          Expanded(
            child: cart.items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: R7Colors.brandRed.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(Icons.shopping_bag_outlined,
                                color: R7Colors.brandRed, size: 30),
                          ),
                          const SizedBox(height: 12),
                          const Text('سلتك فارغة حالياً',
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Text(
                            'اختر وجبتك المفضلة من القائمة أو اطلب من المساعد الذكي.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: (isDark ? R7Colors.cream : R7Colors.night)
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: R7Colors.brandRed,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('تصفح القائمة',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Free delivery progress bar
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cart.freeDeliveryRemaining > 0
                                  ? 'أضف ₪${cart.freeDeliveryRemaining.toStringAsFixed(0)} للحصول على توصيل مجاني'
                                  : 'مبروك! حصلت على توصيل مجاني',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: cart.freeDeliveryProgress,
                                minHeight: 8,
                                backgroundColor:
                                    (isDark ? Colors.white : R7Colors.night)
                                        .withValues(alpha: 0.1),
                                color: R7Colors.addToCartGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Cart items
                      ...cart.items.map((line) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              R7FoodImage(
                                imageUrl: line.menuItem.imageUrl,
                                width: 64,
                                height: 64,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            line.menuItem.nameAr,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => ref
                                              .read(cartProvider.notifier)
                                              .removeItem(line.uid),
                                          child: Icon(
                                            Icons.delete_outline_rounded,
                                            size: 18,
                                            color: (isDark
                                                    ? R7Colors.cream
                                                    : R7Colors.night)
                                                .withValues(alpha: 0.45),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (line.selectedModifiers.isNotEmpty ||
                                        line.spiceLevel != SpiceLevel.mild) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        [
                                          if (line.spiceLevel != SpiceLevel.mild)
                                            'حرارة: ${line.spiceLevel.labelAr}',
                                          ...line.selectedModifiers
                                              .map((m) => m.nameAr),
                                        ].join(' · '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: (isDark
                                                  ? R7Colors.cream
                                                  : R7Colors.night)
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ],
                                    if (line.kitchenNote.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'ملاحظة: ${line.kitchenNote}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: R7Colors.brandRed,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '₪${line.lineTotal.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: [
                                              FontFeature.tabularFigures()
                                            ],
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            _QtyBtn(
                                              icon: Icons.remove_rounded,
                                              onTap: () => ref
                                                  .read(cartProvider.notifier)
                                                  .updateQuantity(line.uid, -1),
                                            ),
                                            SizedBox(
                                              width: 26,
                                              child: Text(
                                                '${line.quantity}',
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  fontFeatures: [
                                                    FontFeature.tabularFigures()
                                                  ],
                                                ),
                                              ),
                                            ),
                                            _QtyBtn(
                                              icon: Icons.add_rounded,
                                              filled: true,
                                              onTap: () => ref
                                                  .read(cartProvider.notifier)
                                                  .updateQuantity(line.uid, 1),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 8),
                      // Coupon section
                      const Row(
                        children: [
                          Icon(Icons.local_offer_rounded,
                              size: 16, color: R7Colors.brandRed),
                          SizedBox(width: 6),
                          Text('كوبون الخصم (جرّب R7WELCOME أو FREEDEL)',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (cart.appliedCoupon != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: R7Colors.addToCartGreen.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color:
                                  R7Colors.addToCartGreen.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${cart.appliedCoupon!.code} — ${cart.appliedCoupon!.titleAr}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: R7Colors.addToCartGreen,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => ref
                                    .read(cartProvider.notifier)
                                    .removeCoupon(),
                                child: const Text(
                                  'إزالة',
                                  style: TextStyle(
                                    color: R7Colors.brandRed,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: TextField(
                                  controller: _couponCtrl,
                                  textCapitalization: TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    hintText: 'R7WELCOME',
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 46,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor:
                                      isDark ? R7Colors.cream : R7Colors.night,
                                  foregroundColor:
                                      isDark ? R7Colors.night : Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _checking ? null : _applyCoupon,
                                child: Text(_checking ? '...' : 'تطبيق',
                                    style: const TextStyle(
                                        fontSize: 12, fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ],
                        ),
                      if (cart.couponMessage != null &&
                          cart.appliedCoupon == null) ...[
                        const SizedBox(height: 6),
                        Text(
                          cart.couponMessage!,
                          style: TextStyle(
                            fontSize: 11,
                            color: cart.couponMessageValid
                                ? R7Colors.addToCartGreen
                                : R7Colors.brandRed,
                          ),
                        ),
                      ],

                      // AI Co-occurrence Upsell
                      if (cart.cartRecommendations.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        const Row(
                          children: [
                            Icon(Icons.auto_awesome_rounded,
                                size: 15, color: R7Colors.brandRed),
                            SizedBox(width: 6),
                            Text('يكمل طلبك بذكاء',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: R7Colors.brandRed)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...cart.cartRecommendations.take(2).map((rec) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: border),
                            ),
                            child: Row(
                              children: [
                                R7FoodImage(
                                  imageUrl: rec.item.imageUrl,
                                  width: 48,
                                  height: 48,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(rec.item.nameAr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700)),
                                      Text(rec.reasonAr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: (isDark
                                                      ? R7Colors.cream
                                                      : R7Colors.night)
                                                  .withValues(alpha: 0.6))),
                                    ],
                                  ),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: R7Colors.addToCartGreen,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(0, 34),
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () {
                                    ref
                                        .read(cartProvider.notifier)
                                        .addItem(rec.item);
                                    showR7Toast(
                                      context,
                                      'أُضيف "${rec.item.nameAr}" للسلة',
                                      tone: R7ToastTone.success,
                                    );
                                  },
                                  child: Text(
                                    '+ ₪${rec.item.price.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
          ),

          // Sticky Totals & Checkout CTA
          if (cart.items.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              decoration: BoxDecoration(
                color: surface,
                border: Border(top: BorderSide(color: border)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    _TotalRow(label: 'المجموع الفرعي', value: '₪${cart.subtotal.toStringAsFixed(0)}'),
                    if (cart.discount > 0)
                      _TotalRow(
                        label: 'الخصم',
                        value: '-₪${cart.discount.toStringAsFixed(0)}',
                        valueColor: R7Colors.addToCartGreen,
                      ),
                    _TotalRow(
                      label: 'رسوم التوصيل',
                      value: cart.deliveryFee == 0
                          ? 'مجاني'
                          : '₪${cart.deliveryFee.toStringAsFixed(0)}',
                    ),
                    Divider(height: 18, color: border),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('الإجمالي النهائي',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800)),
                        Text(
                          '₪${cart.total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: R7Colors.brandRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          context.push('/checkout');
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('إتمام الطلب مباشرة',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800)),
                            Text(
                              '₪${cart.total.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, required this.onTap, this.filled = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: filled ? R7Colors.addToCartGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: filled
              ? null
              : Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.2),
                ),
        ),
        child: Icon(icon, size: 16, color: filled ? Colors.white : null),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.7),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
