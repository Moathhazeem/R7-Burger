import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_food_image.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../ai_chat/presentation/ai_chat_sheet.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../orders/providers/orders_provider.dart';
import '../providers/menu_provider.dart';
import 'meal_builder_sheet.dart';

const _quickSearchTerms = [
  'سماش',
  'دجاج',
  'بطاطا',
  'ترافل',
  'أجنحة',
  'كومبو',
  'شيك',
  'حار',
];

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) {
        setState(() => _showSuggestions = _searchFocus.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider.select((s) => s.user));
    final menu = ref.watch(menuProvider);
    final ongoingOrder = ref.watch(ordersProvider.select((s) => s.ongoingOrder));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? R7Colors.darkSurface : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.09);

    if (_searchCtrl.text != menu.searchQuery) {
      _searchCtrl.value = TextEditingValue(
        text: menu.searchQuery,
        selection: TextSelection.collapsed(offset: menu.searchQuery.length),
      );
    }

    final matches = menu.searchMatches;
    final exactCount = matches.where((m) => !m.isCloseMatch).length;
    final filteredItems = menu.filteredItems;
    final heroItem = menu.items.isNotEmpty ? menu.items.first : null;

    return RefreshIndicator(
      color: R7Colors.brandRed,
      onRefresh: () async {
        await ref.read(menuProvider.notifier).loadMenu();
        await ref.read(menuProvider.notifier).refreshRecommendations();
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Greeting + Offers shortcut
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أهلاً، ${user.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'شو بتحب تطلب اليوم؟',
                      style: TextStyle(
                        fontSize: 12,
                        color: (isDark ? R7Colors.cream : R7Colors.night)
                            .withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => context.push('/coupons'),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: R7Colors.brandRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.local_offer_rounded,
                          size: 14, color: R7Colors.brandRed),
                      SizedBox(width: 4),
                      Text(
                        'العروض',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: R7Colors.brandRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Smart Search Bar
          TextField(
            controller: _searchCtrl,
            focusNode: _searchFocus,
            textInputAction: TextInputAction.search,
            onChanged: (val) =>
                ref.read(menuProvider.notifier).setSearchQuery(val),
            onSubmitted: (_) => _searchFocus.unfocus(),
            decoration: InputDecoration(
              hintText: 'ابحث عن سماش، دجاج، بطاطا، ترافل...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: (isDark ? R7Colors.cream : R7Colors.night)
                    .withValues(alpha: 0.5),
              ),
              suffixIcon: menu.isSearching
                  ? IconButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        ref.read(menuProvider.notifier).setSearchQuery('');
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    )
                  : null,
            ),
          ),

          // Quick search chips when focused and empty
          if (_showSuggestions && !menu.isSearching) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أكثر ما يُبحث عنه',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: (isDark ? R7Colors.cream : R7Colors.night)
                          .withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _quickSearchTerms.map((term) {
                      return InkWell(
                        onTap: () {
                          ref.read(menuProvider.notifier).setCategory('cat-all');
                          ref.read(menuProvider.notifier).setSearchQuery(term);
                          _searchFocus.unfocus();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : R7Colors.cream,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            term,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],

          // Live smart search suggestions dropdown
          if (menu.isSearching && _showSuggestions) ...[
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              clipBehavior: Clip.antiAlias,
              child: matches.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            'ما لقينا منتج مطابق لـ "${menu.searchQuery}"',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'جرّب تبحث عن: برجر، دجاج، بطاطا، أجنحة أو شيك',
                            style: TextStyle(
                              fontSize: 11,
                              color: (isDark ? R7Colors.cream : R7Colors.night)
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : R7Colors.cream.withValues(alpha: 0.7),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                exactCount > 0
                                    ? 'نتائج البحث (${matches.length})'
                                    : 'منتجات قريبة من بحثك (${matches.length})',
                                style: const TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w800),
                              ),
                              const Text(
                                'اضغط للعرض',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: R7Colors.brandRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...matches.take(5).map((m) {
                          return InkWell(
                            onTap: () {
                              _searchFocus.unfocus();
                              showMealBuilderSheet(context, m.item);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              child: Row(
                                children: [
                                  R7FoodImage(
                                    imageUrl: m.item.imageUrl,
                                    width: 44,
                                    height: 44,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                m.item.nameAr,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            if (m.isCloseMatch) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 5,
                                                        vertical: 1),
                                                decoration: BoxDecoration(
                                                  color: R7Colors.ratingGold
                                                      .withValues(alpha: 0.25),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: const Text(
                                                  'قريب',
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFF8C6200),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          '₪${m.item.price.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: R7Colors.brandRed,
                                            fontFeatures: [
                                              FontFeature.tabularFigures()
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton.filled(
                                    style: IconButton.styleFrom(
                                      backgroundColor: R7Colors.addToCartGreen,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(32, 32),
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                    ),
                                    onPressed: () {
                                      ref
                                          .read(cartProvider.notifier)
                                          .addItem(m.item);
                                      showR7Toast(
                                        context,
                                        'أُضيف "${m.item.nameAr}" إلى السلة',
                                        tone: R7ToastTone.success,
                                      );
                                    },
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
            ),
          ],

          // Active ongoing order banner
          if (ongoingOrder != null) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                ref.read(ordersProvider.notifier).setActiveOrder(ongoingOrder.id);
                context.push('/tracking/${ongoingOrder.id}');
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B1B1B) : R7Colors.night,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'طلبك قيد التنفيذ',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: R7Colors.successNeon,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${ongoingOrder.orderNumber} · ${ongoingOrder.timeline.firstWhere((t) => !t.completed, orElse: () => ongoingOrder.timeline.last).titleAr}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          '${ongoingOrder.etaMinutes} د',
                          style: const TextStyle(
                            color: R7Colors.ratingGold,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          'تتبع',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Compact Promo Hero Card
          if (heroItem != null) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => showMealBuilderSheet(context, heroItem),
              child: Container(
                height: 172,
                decoration: BoxDecoration(
                  color: R7Colors.night,
                  borderRadius: BorderRadius.circular(24),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    R7FoodImage(imageUrl: heroItem.imageUrl),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerRight,
                          end: Alignment.centerLeft,
                          colors: [
                            Color(0xE60D0D0D),
                            Color(0x880D0D0D),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'عرض المساء · R7WELCOME',
                            style: TextStyle(
                              color: R7Colors.ratingGold,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'دبل سماش R7 الأصلي',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              SizedBox(height: 3),
                              SizedBox(
                                width: 210,
                                child: Text(
                                  'شريحتا أنجوس مع شيدر معتّقة وصوص R7 المدخن',
                                  maxLines: 2,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: R7Colors.brandRed,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              'اطلب الآن · ₪${heroItem.price.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // AI Recommendations Carousel
          if (menu.recommendations.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded,
                        size: 17, color: R7Colors.brandRed),
                    SizedBox(width: 6),
                    Text('مقترح لك الآن',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800)),
                  ],
                ),
                GestureDetector(
                  onTap: () => showAiChatSheet(context),
                  child: const Text(
                    'اسأل المساعد',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: R7Colors.brandRed,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 178,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: menu.recommendations.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, idx) {
                  final rec = menu.recommendations[idx];
                  return GestureDetector(
                    onTap: () => showMealBuilderSheet(context, rec.item),
                    child: Container(
                      width: 158,
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 92,
                            width: double.infinity,
                            child: R7FoodImage(imageUrl: rec.item.imageUrl),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        rec.reasonAr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: R7Colors.brandRed,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        rec.item.nameAr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '₪${rec.item.price.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          fontFeatures: [
                                            FontFeature.tabularFigures()
                                          ],
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          ref
                                              .read(cartProvider.notifier)
                                              .addItem(rec.item);
                                          showR7Toast(
                                            context,
                                            'أُضيف "${rec.item.nameAr}" للسلة',
                                            tone: R7ToastTone.success,
                                          );
                                        },
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: R7Colors.addToCartGreen,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Icon(Icons.add_rounded,
                                              color: Colors.white, size: 17),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
          ],

          // Categories horizontal chips
          const SizedBox(height: 20),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: menu.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final cat = menu.categories[idx];
                final active = menu.activeCategoryId == cat.id;
                return GestureDetector(
                  onTap: () => ref.read(menuProvider.notifier).setCategory(cat.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? R7Colors.brandRed : surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: active ? R7Colors.brandRed : border,
                      ),
                    ),
                    child: Text(
                      cat.nameAr,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : null,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Spicy & Max price filters
          Row(
            children: [
              GestureDetector(
                onTap: () => ref.read(menuProvider.notifier).toggleSpicyOnly(),
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: menu.spicyOnly ? R7Colors.brandRed : surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: menu.spicyOnly ? R7Colors.brandRed : border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.local_fire_department_rounded,
                          size: 14,
                          color: menu.spicyOnly ? Colors.white : R7Colors.brandRed),
                      const SizedBox(width: 4),
                      Text(
                        'حار فقط',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: menu.spicyOnly ? Colors.white : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => ref.read(menuProvider.notifier).toggleUnder40(),
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: menu.maxPrice == 40
                        ? (isDark ? R7Colors.cream : R7Colors.night)
                        : surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: menu.maxPrice == 40 ? Colors.transparent : border,
                    ),
                  ),
                  child: Text(
                    'أقل من ₪40',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: menu.maxPrice == 40
                          ? (isDark ? R7Colors.night : Colors.white)
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Menu feed header
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                menu.isSearching
                    ? exactCount > 0
                        ? 'نتائج البحث (${filteredItems.length})'
                        : 'منتجات قريبة (${filteredItems.length})'
                    : 'القائمة (${filteredItems.length})',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              if (menu.isSearching)
                GestureDetector(
                  onTap: () {
                    _searchCtrl.clear();
                    ref.read(menuProvider.notifier).setSearchQuery('');
                  },
                  child: const Text(
                    'مسح البحث',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: R7Colors.brandRed,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          if (filteredItems.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border),
              ),
              child: Column(
                children: [
                  const Text('لا توجد أصناف مطابقة',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: R7Colors.brandRed,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      _searchCtrl.clear();
                      ref.read(menuProvider.notifier).resetFilters();
                    },
                    child: const Text('إعادة الضبط',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            )
          else
            ...filteredItems.map((item) {
              final isFav = menu.favorites.contains(item.id);
              return GestureDetector(
                onTap: () => showMealBuilderSheet(context, item),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            R7FoodImage(
                              imageUrl: item.imageUrl,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            Positioned(
                              top: 6,
                              left: 6,
                              child: GestureDetector(
                                onTap: () => ref
                                    .read(menuProvider.notifier)
                                    .toggleFavorite(item.id),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isFav
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 15,
                                    color: isFav
                                        ? R7Colors.actionRed
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 96,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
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
                                          fontFeatures: [
                                            FontFeature.tabularFigures()
                                          ],
                                        ),
                                      ),
                                      Text(
                                        ' · ${item.prepMinutes} د',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: (isDark
                                                  ? R7Colors.cream
                                                  : R7Colors.night)
                                              .withValues(alpha: 0.6),
                                          fontFeatures: const [
                                            FontFeature.tabularFigures()
                                          ],
                                        ),
                                      ),
                                      if (item.isFlashOffer) ...[
                                        const Text(
                                          ' · عرض',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: R7Colors.brandRed,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.nameAr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    item.descriptionAr,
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
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '₪${item.price.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          fontFeatures: [
                                            FontFeature.tabularFigures()
                                          ],
                                        ),
                                      ),
                                      if (item.originalPrice != null) ...[
                                        const SizedBox(width: 5),
                                        Text(
                                          '₪${item.originalPrice!.toStringAsFixed(0)}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            decoration:
                                                TextDecoration.lineThrough,
                                            color: (isDark
                                                    ? R7Colors.cream
                                                    : R7Colors.night)
                                                .withValues(alpha: 0.45),
                                            fontFeatures: const [
                                              FontFeature.tabularFigures()
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: R7Colors.addToCartGreen,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(0, 32),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 11),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () {
                                      ref
                                          .read(cartProvider.notifier)
                                          .addItem(item);
                                      showR7Toast(
                                        context,
                                        'أُضيف "${item.nameAr}" إلى السلة',
                                        tone: R7ToastTone.success,
                                      );
                                    },
                                    icon: const Icon(Icons.add_rounded, size: 15),
                                    label: const Text(
                                      'أضف',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
