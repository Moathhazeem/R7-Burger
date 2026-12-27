import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/r7_theme.dart';
import 'menu_product_card.dart';
import '../providers/menu_provider.dart';

const _categoryIcons = <String, IconData>{
  'cat-all': Icons.fastfood_outlined,
  'cat-smash': Icons.lunch_dining_outlined,
  'cat-chicken': Icons.dinner_dining_outlined,
  'cat-combos': Icons.ramen_dining_outlined,
  'cat-sides': Icons.fastfood_outlined,
  'cat-drinks': Icons.local_cafe_outlined,
};

class MenuCategoriesScreen extends ConsumerStatefulWidget {
  const MenuCategoriesScreen({super.key});

  @override
  ConsumerState<MenuCategoriesScreen> createState() =>
      _MenuCategoriesScreenState();
}

class _MenuCategoriesScreenState extends ConsumerState<MenuCategoriesScreen> {
  String _selectedCategoryId = 'cat-all';
  final Set<String> _activeFilters = {};

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border =
        (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);
    final selectedCategory = menu.categories.firstWhere(
      (category) => category.id == _selectedCategoryId,
      orElse: () => menu.categories.first,
    );
    final categoryProducts = _selectedCategoryId == 'cat-all'
        ? menu.items
        : menu.items
            .where((item) => item.categoryId == _selectedCategoryId)
            .toList();
    final products = categoryProducts.where((item) {
      if (_activeFilters.contains('spicy') && !item.tags.contains('spicy')) {
        return false;
      }
      if (_activeFilters.contains('offers') && !item.isFlashOffer) return false;
      if (_activeFilters.contains('rating') && item.rating < 4.8) return false;
      if (_activeFilters.contains('price') && item.price > 40) return false;
      return true;
    }).toList();
    const filters = [
      ('spicy', 'حار', Icons.local_fire_department_outlined),
      ('offers', 'عروض', Icons.local_offer_outlined),
      ('rating', 'تقييم 4.8+', Icons.star_border_rounded),
      ('price', 'أقل من ₪40', Icons.payments_outlined),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('تصنيفات الوجبات')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 62,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              itemCount: menu.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = menu.categories[index];
                final active = category.id == _selectedCategoryId;
                final icon =
                    _categoryIcons[category.id] ?? Icons.restaurant_outlined;
                return InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () =>
                      setState(() => _selectedCategoryId = category.id),
                  child: Container(
                    height: 38,
                    constraints: const BoxConstraints(maxWidth: 170),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: active ? R7Colors.brandRed : surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: active ? R7Colors.brandRed : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: 17,
                          color: active ? Colors.white : R7Colors.brandRed,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            category.nameAr,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: active ? Colors.white : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              selectedCategory.nameAr,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                for (final filter in filters) ...[
                  FilterChip(
                    avatar: Icon(
                      filter.$3,
                      size: 17,
                      color: _activeFilters.contains(filter.$1)
                          ? Colors.white
                          : R7Colors.brandRed,
                    ),
                    label: Text(filter.$2),
                    selected: _activeFilters.contains(filter.$1),
                    showCheckmark: false,
                    selectedColor: R7Colors.brandRed,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _activeFilters.contains(filter.$1)
                          ? Colors.white
                          : null,
                    ),
                    side: BorderSide(
                      color: _activeFilters.contains(filter.$1)
                          ? R7Colors.brandRed
                          : border,
                    ),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _activeFilters.add(filter.$1);
                      } else {
                        _activeFilters.remove(filter.$1);
                      }
                    }),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('ما في منتجات تطابق الفلاتر'),
                        if (_activeFilters.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () =>
                                setState(() => _activeFilters.clear()),
                            child: const Text('مسح الفلاتر'),
                          ),
                        ],
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, index) {
                      final item = products[index];
                      final category = menu.categories
                              .where((candidate) =>
                                  candidate.id == item.categoryId)
                              .map((candidate) => candidate.nameAr)
                              .firstOrNull ??
                          selectedCategory.nameAr;
                      return MenuProductCard(item: item, category: category);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
