import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_food_image.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../cart/providers/cart_provider.dart';
import '../models/menu_models.dart';
import '../providers/menu_provider.dart';
import 'meal_builder_sheet.dart';

class MenuProductCard extends ConsumerWidget {
  const MenuProductCard(
      {super.key, required this.item, required this.category});

  final MenuItem item;
  final String category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFavorite = ref.watch(
      menuProvider.select((menu) => menu.favorites.contains(item.id)),
    );
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border =
        (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                InkWell(
                  onTap: () => showMealBuilderSheet(context, item),
                  child: R7FoodImage(imageUrl: item.imageUrl),
                ),
                Positioned(
                  top: 5,
                  right: 5,
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints.tightFor(
                      width: 34,
                      height: 34,
                    ),
                    padding: EdgeInsets.zero,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.52),
                      foregroundColor:
                          isFavorite ? const Color(0xFFEF4444) : Colors.white,
                    ),
                    onPressed: () =>
                        ref.read(menuProvider.notifier).toggleFavorite(item.id),
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: R7Colors.ratingGold),
                      const SizedBox(width: 2),
                      Text(
                        item.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  InkWell(
                    onTap: () => showMealBuilderSheet(context, item),
                    child: Text(
                      item.nameAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: (isDark ? R7Colors.cream : R7Colors.night)
                          .withValues(alpha: 0.58),
                    ),
                  ),
                  Text(
                    '₪${item.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 34,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: R7Colors.addToCartGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        ref.read(cartProvider.notifier).addItem(item);
                        showR7Toast(
                          context,
                          'أُضيف "${item.nameAr}" إلى السلة',
                          tone: R7ToastTone.success,
                        );
                      },
                      icon:
                          const Icon(Icons.shopping_basket_outlined, size: 15),
                      label: const Text(
                        'أضف للسلة',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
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
