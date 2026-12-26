import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../cart/presentation/cart_sheet.dart';
import '../models/order_models.dart';
import '../providers/orders_provider.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider).orders;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);

    final filtered = orders.where((o) {
      if (_filter == 'all') return true;
      if (_filter == 'active') return o.isActive;
      if (_filter == 'delivered') return o.status == OrderStatus.delivered;
      return o.status == OrderStatus.cancelled;
    }).toList();

    const tabs = [
      ('all', 'الكل'),
      ('active', 'النشطة'),
      ('delivered', 'المكتملة'),
      ('cancelled', 'الملغاة'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text('سجل الطلبات',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Row(
            children: tabs.map((t) {
              final active = _filter == t.$1;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _filter = t.$1),
                  child: Container(
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? R7Colors.brandRed : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      t.$2,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : null,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                const Text('لا توجد طلبات ضمن هذا التصنيف',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: R7Colors.brandRed,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => context.go('/'),
                  child: const Text('اطلب الآن',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          )
        else
          ...filtered.map((order) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.orderNumber,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            '${order.status.labelAr} · ${order.address.labelAr}',
                            style: TextStyle(
                              fontSize: 11,
                              color: (isDark ? R7Colors.cream : R7Colors.night)
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '₪${order.total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 18, color: border),
                  Text(
                    order.items
                        .map((l) => '${l.quantity}× ${l.menuItem.nameAr}')
                        .join(' · '),
                    style: TextStyle(
                      fontSize: 12,
                      color: (isDark ? R7Colors.cream : R7Colors.night)
                          .withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              isDark ? R7Colors.cream : R7Colors.night,
                          foregroundColor:
                              isDark ? R7Colors.night : Colors.white,
                          minimumSize: const Size(0, 38),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11)),
                        ),
                        onPressed: () {
                          ref
                              .read(ordersProvider.notifier)
                              .setActiveOrder(order.id);
                          context.push('/tracking/${order.id}');
                        },
                        child: Text(
                          order.isActive ? 'تتبع مباشر' : 'عرض التفاصيل',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: R7Colors.addToCartGreen,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 38),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11)),
                        ),
                        onPressed: () {
                          ref.read(ordersProvider.notifier).reorder(order);
                          showR7Toast(
                            context,
                            'تمت إعادة إضافة أصناف الطلب ${order.orderNumber} للسلة',
                            tone: R7ToastTone.success,
                          );
                          showCartSheet(context);
                        },
                        icon: const Icon(Icons.replay_rounded, size: 16),
                        label: const Text('إعادة الطلب',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
