import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_food_image.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../cart/providers/cart_provider.dart';
import 'meal_builder_sheet.dart';
import '../providers/menu_provider.dart';

class ProductSearchScreen extends ConsumerStatefulWidget {
  const ProductSearchScreen({super.key});

  @override
  ConsumerState<ProductSearchScreen> createState() =>
      _ProductSearchScreenState();
}

class _ProductSearchScreenState extends ConsumerState<ProductSearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider);
    final matches = menu.searchMatches;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final muted =
        (isDark ? R7Colors.cream : R7Colors.night).withValues(alpha: 0.58);

    return Scaffold(
      appBar: AppBar(title: const Text('ابحث عن وجبتك')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (value) =>
                  ref.read(menuProvider.notifier).setSearchQuery(value),
              decoration: InputDecoration(
                hintText: 'اسم الوجبة، المكونات أو التصنيف',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  tooltip: 'مسح البحث',
                  onPressed: () {
                    _searchController.clear();
                    ref.read(menuProvider.notifier).setSearchQuery('');
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ),
          Expanded(
            child: !menu.isSearching
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_rounded, size: 42, color: muted),
                        const SizedBox(height: 8),
                        Text('اكتب اسم المنتج أو مكوّنًا للبحث',
                            style: TextStyle(color: muted)),
                      ],
                    ),
                  )
                : matches.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off_rounded,
                                size: 42, color: muted),
                            const SizedBox(height: 8),
                            const Text('ما لقينا منتجات تطابق بحثك'),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: matches.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = matches[index].item;
                          return Material(
                            color: surface,
                            borderRadius: BorderRadius.circular(16),
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              leading: R7FoodImage(
                                imageUrl: item.imageUrl,
                                width: 52,
                                height: 52,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              title: Text(
                                item.nameAr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '₪${item.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: R7Colors.brandRed,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              trailing: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 7),
                                  backgroundColor: R7Colors.brandRed,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(105, 42),
                                ),
                                onPressed: () {
                                  ref.read(cartProvider.notifier).addItem(item);
                                  showR7Toast(
                                    context,
                                    'أُضيف "${item.nameAr}" إلى السلة',
                                    tone: R7ToastTone.success,
                                  );
                                },
                                icon: const Icon(
                                  Icons.shopping_basket_outlined,
                                  size: 15,
                                ),
                                label: const Text(
                                  'أضف للسلة',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              onTap: () => showMealBuilderSheet(context, item),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
