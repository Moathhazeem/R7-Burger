import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/r7_theme.dart';
import '../../auth/providers/auth_provider.dart';
import '../../orders/providers/orders_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications =
        ref.watch(authProvider.select((a) => a.notifications));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(authProvider.notifier).markAllNotificationsRead(),
            child: const Text(
              'تحديد الكل كمقروء',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: R7Colors.brandRed,
              ),
            ),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(child: Text('لا توجد إشعارات حالياً'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final n = notifications[idx];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: n.orderId == null
                      ? null
                      : () {
                          ref
                              .read(ordersProvider.notifier)
                              .setActiveOrder(n.orderId!);
                          context.push('/tracking/${n.orderId}');
                        },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: n.read
                          ? surface
                          : R7Colors.brandRed.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: n.read
                            ? border
                            : R7Colors.brandRed.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                n.titleAr,
                                style: const TextStyle(
                                    fontSize: 13.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                            Text(
                              n.createdAt,
                              style: TextStyle(
                                fontSize: 10.5,
                                color: (isDark ? R7Colors.cream : R7Colors.night)
                                    .withValues(alpha: 0.55),
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          n.bodyAr,
                          style: TextStyle(
                            fontSize: 12,
                            color: (isDark ? R7Colors.cream : R7Colors.night)
                                .withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
