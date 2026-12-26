import 'package:flutter/material.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/constants/r7_config.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_food_image.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key, this.onAccept});
  final VoidCallback? onAccept;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: R7Colors.brandRed,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الشروط والأحكام',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'R7 Burger & Maxecani',
              style: TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                R7FoodImage(
                  imageUrl: R7Config.brandLogoPath,
                  isLogo: true,
                  width: 46,
                  height: 46,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'باستخدامك لتطبيق R7 Burger & Maxecani أو إنشاء حساب جديد، فإنك توافق على الشروط والأحكام التالية الخاصة بالطلبات والتوصيل.',
                    style: TextStyle(fontSize: 12, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...R7Seed.termsSections.map(
            (sec) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sec.title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: R7Colors.brandRed,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    sec.body,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.55,
                      color: (isDark ? R7Colors.cream : R7Colors.night)
                          .withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'آخر تحديث: ديسمبر 2026 · مطعم R7 Burger & Maxecani — نابلس',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: (isDark ? R7Colors.cream : R7Colors.night)
                  .withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: surface,
          border: Border(top: BorderSide(color: border)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: R7Colors.addToCartGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    onAccept?.call();
                    Navigator.of(context).pop(true);
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: const Text('أوافق على الشروط',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('رجوع'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
