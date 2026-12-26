import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../cart/presentation/cart_sheet.dart';
import '../../cart/providers/cart_provider.dart';

class CouponsScreen extends ConsumerWidget {
  const CouponsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coupons = ref.watch(cartProvider.select((c) => c.coupons));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);

    return Scaffold(
      appBar: AppBar(title: const Text('الكوبونات والعروض')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: coupons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, idx) {
          final c = coupons[idx];
          return Container(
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
                    Text(
                      c.code,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: R7Colors.brandRed,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      'ينتهي ${c.expiresAt}',
                      style: TextStyle(
                        fontSize: 11,
                        color: (isDark ? R7Colors.cream : R7Colors.night)
                            .withValues(alpha: 0.55),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(c.titleAr,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  c.descriptionAr,
                  style: TextStyle(
                    fontSize: 12,
                    color: (isDark ? R7Colors.cream : R7Colors.night)
                        .withValues(alpha: 0.68),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: R7Colors.brandRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final res = await ref
                              .read(cartProvider.notifier)
                              .applyCoupon(c.code);
                          if (!context.mounted) return;
                          showR7Toast(
                            context,
                            res.messageAr,
                            tone: res.valid
                                ? R7ToastTone.success
                                : R7ToastTone.error,
                          );
                          showCartSheet(context);
                        },
                        child: const Text('تطبيق على السلة',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      style: IconButton.styleFrom(
                        side: BorderSide(color: border),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: c.code));
                        showR7Toast(context, 'تم نسخ الكوبون ${c.code}',
                            tone: R7ToastTone.success);
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
