import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/r7_catalog_seed.dart';
import '../../../core/network/dio_client.dart';
import '../models/menu_models.dart';

class MenuResponse {
  const MenuResponse({required this.categories, required this.items});
  final List<MenuCategory> categories;
  final List<MenuItem> items;
}

class MenuRepository {
  MenuRepository(this._client);
  final DioClient _client;

  MenuItem _normalizeItemImage(MenuItem item) {
    final raw = item.imageUrl.trim();
    if (raw.isEmpty) {
      return MenuItem.fromJson({
        ...item.toJson(),
        'imageUrl': R7Seed.fallbackAssetForItem(item),
      });
    }
    if (raw.startsWith('assets/')) {
      return item;
    }
    // Prefer bundled local assets for known relative backend paths to avoid CORS/404 on Web & offline Mobile.
    final isAbsolute = raw.startsWith('http://') || raw.startsWith('https://');
    if (!isAbsolute) {
      final localAsset = R7Seed.resolveLocalAsset(raw);
      if (localAsset != null) {
        return MenuItem.fromJson({
          ...item.toJson(),
          'imageUrl': localAsset,
        });
      }
    }
    return item;
  }

  RecommendationItem _normalizeRecImage(RecommendationItem rec) {
    final normalized = _normalizeItemImage(rec.item);
    if (identical(normalized, rec.item)) return rec;
    return RecommendationItem(
      item: normalized,
      score: rec.score,
      reasonAr: rec.reasonAr,
      strategy: rec.strategy,
    );
  }

  Future<MenuResponse> fetchMenu({
    String category = 'all',
    String? query,
    bool spicyOnly = false,
    double maxPrice = 0,
  }) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        '/menu',
        queryParameters: {
          'category': category,
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          if (spicyOnly) 'spicy': 'true',
          if (maxPrice > 0) 'maxPrice': maxPrice,
        },
      );
      final data = res.data ?? const {};
      final cats = (data['categories'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(MenuCategory.fromJson)
          .toList();
      final items = (data['items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(MenuItem.fromJson)
          .map(_normalizeItemImage)
          .toList();
      return MenuResponse(
        categories: cats.isNotEmpty ? cats : R7Seed.categories,
        items: items.isNotEmpty ? items : R7Seed.menuItems,
      );
    } catch (_) {
      return const MenuResponse(
        categories: R7Seed.categories,
        items: R7Seed.menuItems,
      );
    }
  }

  Future<List<RecommendationItem>> fetchHomeRecommendations({
    required List<String> favorites,
    required List<String> recentOrders,
    required List<String> prefs,
  }) async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>(
        '/recommendations/home',
        queryParameters: {
          'favorites': favorites.join(','),
          'recentOrders': recentOrders.join(','),
          'prefs': prefs.join(','),
          'hour': DateTime.now().hour,
        },
      );
      final list = (res.data?['recommendations'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RecommendationItem.fromJson)
          .map(_normalizeRecImage)
          .toList();
      if (list.isNotEmpty) return list;
    } catch (_) {}
    return R7Seed.menuItems
        .take(4)
        .map(
          (item) => RecommendationItem(
            item: item,
            score: item.rating * 18,
            reasonAr: item.isFlashOffer ? 'عرض خاص الآن' : 'الأكثر طلباً في R7',
            strategy: 'trending',
          ),
        )
        .toList();
  }

  Future<List<RecommendationItem>> fetchCartRecommendations(
    List<String> cartItemIds,
  ) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        '/recommendations/cart',
        data: {'itemIds': cartItemIds},
      );
      final list = (res.data?['recommendations'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RecommendationItem.fromJson)
          .map(_normalizeRecImage)
          .toList();
      if (list.isNotEmpty) return list;
    } catch (_) {}
    return R7Seed.menuItems
        .where((m) =>
            !cartItemIds.contains(m.id) &&
            (m.tags.contains('sides') || m.tags.contains('sweet')))
        .take(2)
        .map(
          (item) => RecommendationItem(
            item: item,
            score: 75,
            reasonAr: 'أكمل وجبتك بإضافة مميزة',
            strategy: 'combo_upsell',
          ),
        )
        .toList();
  }

  Future<List<RecommendationItem>> fetchProductRecommendations({
    required MenuItem current,
    required List<MenuItem> catalog,
    required List<String> categoryHistory,
    required List<String> pastItemSlugs,
    List<String> favoriteSlugs = const [],
    List<String> cartItemSlugs = const [],
  }) async {
    final fallback = catalog
        .where((item) => item.id != current.id && item.available)
        .map((item) {
          final affinity = categoryHistory.contains(item.categoryId) ? 20 : 0;
          final history = pastItemSlugs.contains(item.slug) ? 8 : 0;
          final comboUpsell = current.comboUpsellIds.contains(item.id) ? 25 : 0;
          return RecommendationItem(
            item: item,
            score: item.rating * 10 + affinity + history + comboUpsell,
            reasonAr: comboUpsell > 0
                ? 'اقتراح يكمل اختيارك'
                : affinity > 0
                    ? 'من الفئات التي تفضلها'
                    : 'اختيار مميز من قائمتنا',
            strategy: 'category_affinity',
          );
        })
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/recommendations',
        data: {
          'currentProductId': current.id,
          'currentProductSlug': current.slug,
          'categoryHistory': categoryHistory,
          'pastItemSlugs': pastItemSlugs,
          'favoriteSlugs': favoriteSlugs,
          'cartItemSlugs': cartItemSlugs,
          'interactions': pastItemSlugs
              .map((slug) => {'itemSlug': slug, 'action': 'order'})
              .toList(),
        },
        options: Options(
          connectTimeout: const Duration(seconds: 2),
          sendTimeout: const Duration(seconds: 2),
          receiveTimeout: const Duration(seconds: 4),
        ),
      );
      final rows = response.data?['recommendations'] as List<dynamic>? ?? const [];
      final bySlug = {for (final item in catalog) item.slug: item};
      final result = <RecommendationItem>[];
      for (final row in rows.whereType<Map<String, dynamic>>()) {
        final slug = row['slug'] as String?;
        final item = bySlug[slug];
        if (item == null || item.id == current.id || item.slug == current.slug) continue;
        result.add(RecommendationItem(
          item: item,
          score: 100.0 - result.length,
          reasonAr: row['reasonAr'] as String? ?? 'نوصي بتجربتها',
          strategy: 'ai',
        ));
      }
      if (result.isNotEmpty) return result.take(3).toList();
    } catch (_) {}
    return fallback.take(3).toList();
  }
}

final menuRepositoryProvider = Provider<MenuRepository>(
  (ref) => MenuRepository(ref.watch(dioClientProvider)),
);
